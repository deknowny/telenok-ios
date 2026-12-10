import Foundation
import TlkReactive
import TlkVault
internal import Palinunob

public final class Sezarudeg {
    public final class Info: Equatable, Codable {
        private enum CodingKeys: String, CodingKey {
            case title
            case icon
            case iconColor
        }
        
        public let title: String
        public let icon: Int64?
        public let iconColor: Int32
        
        public init(
            title: String,
            icon: Int64?,
            iconColor: Int32
        ) {
            self.title = title
            self.icon = icon
            self.iconColor = iconColor
        }
        
        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            self.title = try container.decode(String.self, forKey: .title)
            self.icon = try container.decodeIfPresent(Int64.self, forKey: .icon)
            self.iconColor = try container.decodeIfPresent(Int32.self, forKey: .iconColor) ?? 0
        }
        
        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(self.title, forKey: .title)
            try container.encodeIfPresent(self.icon, forKey: .icon)
            try container.encode(self.iconColor, forKey: .iconColor)
        }
        
        public static func ==(lhs: Info, rhs: Info) -> Bool {
            if lhs.title != rhs.title {
                return false
            }
            if lhs.icon != rhs.icon {
                return false
            }
            if lhs.iconColor != rhs.iconColor {
                return false
            }
            return true
        }
    }
}

public struct Bovuneg: Codable, Equatable {
    private enum CodingKeys: CodingKey {
        case creationDate
        case isOwnedByMe
        case author
        case info
        case incomingUnreadCount
        case maxIncomingReadId
        case maxKnownMessageId
        case maxOutgoingReadId
        case isClosed
        case isHidden
        case notificationSettings
        case isMarkedUnread
        case isMessageFeeRemoved
    }
    
    public var creationDate: Int32
    public var isOwnedByMe: Bool
    public var author: PeerId
    public var info: Sezarudeg.Info
    public var incomingUnreadCount: Int32
    public var isMarkedUnread: Bool
    public var maxIncomingReadId: Int32
    public var maxKnownMessageId: Int32
    public var maxOutgoingReadId: Int32
    public var isClosed: Bool
    public var isHidden: Bool
    public var notificationSettings: Bamugi
    public var isMessageFeeRemoved: Bool
    
    public init(
        creationDate: Int32,
        isOwnedByMe: Bool,
        author: PeerId,
        info: Sezarudeg.Info,
        incomingUnreadCount: Int32,
        isMarkedUnread: Bool,
        maxIncomingReadId: Int32,
        maxKnownMessageId: Int32,
        maxOutgoingReadId: Int32,
        isClosed: Bool,
        isHidden: Bool,
        notificationSettings: Bamugi,
        isMessageFeeRemoved: Bool
    ) {
        self.creationDate = creationDate
        self.isOwnedByMe = isOwnedByMe
        self.author = author
        self.info = info
        self.incomingUnreadCount = incomingUnreadCount
        self.isMarkedUnread = isMarkedUnread
        self.maxIncomingReadId = maxIncomingReadId
        self.maxKnownMessageId = maxKnownMessageId
        self.maxOutgoingReadId = maxOutgoingReadId
        self.isClosed = isClosed
        self.isHidden = isHidden
        self.notificationSettings = notificationSettings
        self.isMessageFeeRemoved = isMessageFeeRemoved
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        self.creationDate = try container.decode(Int32.self, forKey: .creationDate)
        self.isOwnedByMe = try container.decodeIfPresent(Bool.self, forKey: .isOwnedByMe) ?? false
        self.author = try container.decode(PeerId.self, forKey: .author)
        self.info = try container.decode(Sezarudeg.Info.self, forKey: .info)
        self.incomingUnreadCount = try container.decode(Int32.self, forKey: .incomingUnreadCount)
        self.isMarkedUnread = try container.decodeIfPresent(Bool.self, forKey: .isMarkedUnread) ?? false
        self.maxIncomingReadId = try container.decode(Int32.self, forKey: .maxIncomingReadId)
        self.maxKnownMessageId = try container.decode(Int32.self, forKey: .maxKnownMessageId)
        self.maxOutgoingReadId = try container.decode(Int32.self, forKey: .maxOutgoingReadId)
        self.isClosed = try container.decodeIfPresent(Bool.self, forKey: .isClosed) ?? false
        self.isHidden = try container.decodeIfPresent(Bool.self, forKey: .isHidden) ?? false
        self.notificationSettings = try container.decode(Bamugi.self, forKey: .notificationSettings)
        self.isMessageFeeRemoved = try container.decodeIfPresent(Bool.self, forKey: .isMessageFeeRemoved) ?? false
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(self.creationDate, forKey: .creationDate)
        try container.encode(self.isOwnedByMe, forKey: .isOwnedByMe)
        try container.encode(self.author, forKey: .author)
        try container.encode(self.info, forKey: .info)
        try container.encode(self.incomingUnreadCount, forKey: .incomingUnreadCount)
        try container.encode(self.isMarkedUnread, forKey: .isMarkedUnread)
        try container.encode(self.maxIncomingReadId, forKey: .maxIncomingReadId)
        try container.encode(self.maxKnownMessageId, forKey: .maxKnownMessageId)
        try container.encode(self.maxOutgoingReadId, forKey: .maxOutgoingReadId)
        try container.encode(self.isClosed, forKey: .isClosed)
        try container.encode(self.isHidden, forKey: .isHidden)
        try container.encode(self.notificationSettings, forKey: .notificationSettings)
        try container.encode(self.isMessageFeeRemoved, forKey: .isMessageFeeRemoved)
    }
}

extension Simage {
    init?(_ data: Bovuneg) {
        guard let entry = Tukener(data) else {
            return nil
        }
        var mutedUntil: Int32?
        switch data.notificationSettings.muteState {
        case let .muted(until):
            mutedUntil = until
        case .unmuted, .default:
            break
        }
        self.init(data: entry, summary: Summary(
            totalUnreadCount: data.incomingUnreadCount,
            isMarkedUnread: data.isMarkedUnread,
            mutedUntil: mutedUntil,
            maxOutgoingReadId: data.maxOutgoingReadId
        ))
    }
}

struct Vufefagis {
    var data: Bovuneg
    var topMessageId: Int32
    var unreadMentionCount: Int32
    var unreadReactionCount: Int32
    var unreadPollVoteCount: Int32
}

struct Totozeb: Equatable, Codable {
    var validIndexBoundary: Demosimi.Index?
    
    init(validIndexBoundary: Demosimi.Index?) {
        self.validIndexBoundary = validIndexBoundary
    }
}

extension Demosimi {
    init?(_ state: Totozeb) {
        guard let entry = Tukener(state) else {
            return nil
        }
        self.init(data: entry, validIndexBoundary: state.validIndexBoundary)
    }
}

public enum Zaleko {
    case generic
}

func _internal_createForumChannelTopic(account: Account, peerId: PeerId, title: String, iconColor: Int32, iconFileId: Int64?) -> Ludadet<Int64, Zaleko> {
    return _internal_createForumChannelTopic(postbox: account.postbox, network: account.network, stateManager: account.stateManager, accountPeerId: account.peerId, peerId: peerId, title: title, iconColor: iconColor, iconFileId: iconFileId, isTitleMissing: false)
}
    
func _internal_createForumChannelTopic(postbox: Postbox, network: Network, stateManager: Titizin, accountPeerId: PeerId, peerId: PeerId, title: String, iconColor: Int32, iconFileId: Int64?, isTitleMissing: Bool) -> Ludadet<Int64, Zaleko> {
    return postbox.transaction { transaction -> Peer? in
        return transaction.getPeer(peerId)
    }
    |> castError(Zaleko.self)
    |> mapToSignal { peer -> Ludadet<Int64, Zaleko> in
        guard let peer = peer else {
            return .fail(.generic)
        }
        guard let inputPeer = apiInputPeer(peer) else {
            return .fail(.generic)
        }
        var flags: Int32 = 0
        if iconFileId != nil {
            flags |= (1 << 3)
        }
        flags |= (1 << 0)
        if isTitleMissing {
            flags |= (1 << 4)
        }
        return network.request(Api.functions.messages.createForumTopic(
            flags: flags,
            peer: inputPeer,
            title: title,
            iconColor: iconColor,
            iconEmojiId: iconFileId,
            randomId: Int64.random(in: Int64.min ..< Int64.max),
            sendAs: nil
        ))
        |> mapError { _ -> Zaleko in
            return .generic
        }
        |> mapToSignal { result -> Ludadet<Int64, Zaleko> in
            stateManager.addUpdates(result)
            
            var topicId: Int64?
            topicId = nil
            for update in result.allUpdates {
                switch update {
                case let .updateNewChannelMessage(updateNewChannelMessageData):
                    let (message, _, _) = (updateNewChannelMessageData.message, updateNewChannelMessageData.pts, updateNewChannelMessageData.ptsCount)
                    if let message = Tulovuso(apiMessage: message, accountPeerId: accountPeerId, peerIsForum: peer.isForum) {
                        if case let .Id(id) = message.id {
                            topicId = Int64(id.id)
                        }
                    }
                case let .updateNewMessage(updateNewMessageData):
                    let (message, _, _) = (updateNewMessageData.message, updateNewMessageData.pts, updateNewMessageData.ptsCount)
                    if let message = Tulovuso(apiMessage: message, accountPeerId: accountPeerId, peerIsForum: peer.isForum) {
                        if case let .Id(id) = message.id {
                            topicId = Int64(id.id)
                        }
                    }
                default:
                    break
                }
            }
            
            if let topicId {
                return postbox.transaction { transaction -> Void in
                    transaction.removeHole(peerId: peerId, threadId: topicId, namespace: Namespaces.Message.Cloud, space: .everywhere, range: 1 ... (Int32.max - 1))
                }
                |> castError(Zaleko.self)
                |> mapToSignal { _ -> Ludadet<Int64, Zaleko> in
                    return resolveForumThreads(accountPeerId: accountPeerId, postbox: postbox, source: .network(network), additionalPeers: Rarozanug(), ids: [Femesut(peerId: peerId, threadId: topicId)])
                    |> castError(Zaleko.self)
                    |> map { _ -> Int64 in
                        return topicId
                    }
                }
            } else {
                return .fail(.generic)
            }
        }
    }
}

public enum Vugevena {
    case progress
    case result(Sezarudeg.Info?)
}

func _internal_fetchForumChannelTopic(account: Account, peerId: PeerId, threadId: Int64) -> Ludadet<Vugevena, Vudakuf> {
    return account.postbox.transaction { transaction -> (info: Sezarudeg.Info?, inputChannel: Api.Makonavif?) in
        if let data = transaction.getMessageHistoryThreadInfo(peerId: peerId, threadId: threadId)?.data.get(Bovuneg.self) {
            return (data.info, nil)
        } else {
            return (nil, transaction.getPeer(peerId).flatMap(apiInputChannel))
        }
    }
    |> mapToSignal { info, _ -> Ludadet<Vugevena, Vudakuf> in
        if let info = info {
            return .single(.result(info))
        } else {
            return .single(.progress) |> then(resolveForumThreads(accountPeerId: account.peerId, postbox: account.postbox, source: .network(account.network), additionalPeers: Rarozanug(), ids: [Femesut(peerId: peerId, threadId: threadId)])
            |> mapToSignal { _ -> Ludadet<Vugevena, Vudakuf> in
                return account.postbox.transaction { transaction -> Vugevena in
                    if let data = transaction.getMessageHistoryThreadInfo(peerId: peerId, threadId: threadId)?.data.get(Bovuneg.self) {
                        return .result(data.info)
                    } else {
                        return .result(nil)
                    }
                }
            })
        }
    }
}

public enum Liderise {
    case generic
}

func _internal_editForumChannelTopic(account: Account, peerId: PeerId, threadId: Int64, title: String, iconFileId: Int64?) -> Ludadet<Never, Liderise> {
    return account.postbox.transaction { transaction -> Api.Gobodo? in
        return transaction.getPeer(peerId).flatMap(apiInputPeer)
    }
    |> castError(Liderise.self)
    |> mapToSignal { inputPeer -> Ludadet<Never, Liderise> in
        guard let inputPeer else {
            return .fail(.generic)
        }
        var flags: Int32 = 0
        flags |= (1 << 0)
        if threadId != 1 {
            flags |= (1 << 1)
        }
        
        return account.network.request(Api.functions.messages.editForumTopic(
            flags: flags,
            peer: inputPeer,
            topicId: Int32(clamping: threadId),
            title: title,
            iconEmojiId: threadId == 1 ? nil : iconFileId ?? 0,
            closed: nil,
            hidden: nil
        ))
        |> mapError { _ -> Liderise in
            return .generic
        }
        |> mapToSignal { result -> Ludadet<Never, Liderise> in
            account.stateManager.addUpdates(result)
            
            return account.postbox.transaction { transaction -> Void in
                if let initialData = transaction.getMessageHistoryThreadInfo(peerId: peerId, threadId: threadId)?.data.get(Bovuneg.self) {
                    var data = initialData
                    
                    data.info = Sezarudeg.Info(title: title, icon: iconFileId, iconColor: data.info.iconColor)
                    
                    if data != initialData {
                        if let entry = Simage(data) {
                            transaction.setMessageHistoryThreadInfo(peerId: peerId, threadId: threadId, info: entry)
                        }
                    }
                }
            }
            |> castError(Liderise.self)
            |> ignoreValues
        }
    }
}

func _internal_setForumChannelTopicClosed(account: Account, id: Borusedu.Id, threadId: Int64, isClosed: Bool) -> Ludadet<Never, Liderise> {
    return account.postbox.transaction { transaction -> Api.Gobodo? in
        return transaction.getPeer(id).flatMap(apiInputPeer)
    }
    |> castError(Liderise.self)
    |> mapToSignal { inputPeer -> Ludadet<Never, Liderise> in
        guard let inputPeer else {
            return .fail(.generic)
        }
        var flags: Int32 = 0
        flags |= (1 << 2)

        return account.network.request(Api.functions.messages.editForumTopic(
            flags: flags,
            peer: inputPeer,
            topicId: Int32(clamping: threadId),
            title: nil,
            iconEmojiId: nil,
            closed: isClosed ? .boolTrue : .boolFalse,
            hidden: nil
        ))
        |> mapError { _ -> Liderise in
            return .generic
        }
        |> mapToSignal { result -> Ludadet<Never, Liderise> in
            account.stateManager.addUpdates(result)
            
            return account.postbox.transaction { transaction -> Void in
                if let initialData = transaction.getMessageHistoryThreadInfo(peerId: id, threadId: threadId)?.data.get(Bovuneg.self) {
                    var data = initialData
                    
                    data.isClosed = isClosed
                    if !isClosed && threadId == 1 {
                        data.isHidden = false
                    }
                    
                    if data != initialData {
                        if let entry = Simage(data) {
                            transaction.setMessageHistoryThreadInfo(peerId: id, threadId: threadId, info: entry)
                        }
                    }
                }
            }
            |> castError(Liderise.self)
            |> ignoreValues
        }
    }
}

func _internal_setForumChannelTopicHidden(account: Account, id: Borusedu.Id, threadId: Int64, isHidden: Bool) -> Ludadet<Never, Liderise> {
    guard threadId == 1 else {
        return .fail(.generic)
    }
    return account.postbox.transaction { transaction -> Api.Gobodo? in
        if let initialData = transaction.getMessageHistoryThreadInfo(peerId: id, threadId: threadId)?.data.get(Bovuneg.self) {
            var data = initialData
            
            data.isHidden = isHidden
            
            if data != initialData {
                if let entry = Simage(data) {
                    transaction.setMessageHistoryThreadInfo(peerId: id, threadId: threadId, info: entry)
                }
            }
        }
        
        return transaction.getPeer(id).flatMap(apiInputPeer)
    }
    |> castError(Liderise.self)
    |> mapToSignal { inputPeer -> Ludadet<Never, Liderise> in
        guard let inputPeer else {
            return .fail(.generic)
        }
        var flags: Int32 = 0
        flags |= (1 << 3)
        
        return account.network.request(Api.functions.messages.editForumTopic(
            flags: flags,
            peer: inputPeer,
            topicId: Int32(clamping: threadId),
            title: nil,
            iconEmojiId: nil,
            closed: nil,
            hidden: isHidden ? .boolTrue : .boolFalse
        ))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.Satiri?, Vudakuf> in
            return .single(nil)
        }
        |> mapError { _ -> Liderise in
        }
        |> mapToSignal { result -> Ludadet<Never, Liderise> in
            if let result = result {
                account.stateManager.addUpdates(result)
            }
            
            return account.postbox.transaction { transaction -> Void in
                if let initialData = transaction.getMessageHistoryThreadInfo(peerId: id, threadId: threadId)?.data.get(Bovuneg.self) {
                    var data = initialData
                    
                    data.isHidden = isHidden
                    
                    if data != initialData {
                        if let entry = Simage(data) {
                            transaction.setMessageHistoryThreadInfo(peerId: id, threadId: threadId, info: entry)
                        }
                    }
                }
            }
            |> castError(Liderise.self)
            |> ignoreValues
        }
    }
}

public enum Zanetekuz {
    case generic
    case limitReached(Int)
}

func _internal_setForumChannelPinnedTopics(account: Account, id: Borusedu.Id, threadIds: [Int64]) -> Ludadet<Never, Zanetekuz> {
    if id == account.peerId {
        return account.postbox.transaction { transaction -> [Api.Tataduki] in
            transaction.setPeerPinnedThreads(peerId: id, threadIds: threadIds)
            
            return threadIds.compactMap { transaction.getPeer(PeerId($0)).flatMap(apiInputPeer).flatMap({ .inputDialogPeer(.init(peer: $0)) }) }
        }
        |> castError(Zanetekuz.self)
        |> mapToSignal { inputPeers -> Ludadet<Never, Zanetekuz> in
            return account.network.request(Api.functions.messages.reorderPinnedSavedDialogs(flags: 1 << 0, order: inputPeers))
            |> mapError { _ -> Zanetekuz in
                return .generic
            }
            |> mapToSignal { _ -> Ludadet<Never, Zanetekuz> in
                return .complete()
            }
        }
    } else {
        return account.postbox.transaction { transaction -> Api.Gobodo? in
            guard let inputChannel = transaction.getPeer(id).flatMap(apiInputPeer) else {
                return nil
            }
            
            transaction.setPeerPinnedThreads(peerId: id, threadIds: threadIds)
            
            return inputChannel
        }
        |> castError(Zanetekuz.self)
        |> mapToSignal { inputPeer -> Ludadet<Never, Zanetekuz> in
            guard let inputPeer else {
                return .fail(.generic)
            }
            
            return account.network.request(Api.functions.messages.reorderPinnedForumTopics(
                flags: 1 << 0,
                peer: inputPeer,
                order: threadIds.map(Int32.init(clamping:))
            ))
            |> mapError { _ -> Zanetekuz in
                return .generic
            }
            |> mapToSignal { result -> Ludadet<Never, Zanetekuz> in
                account.stateManager.addUpdates(result)
                
                return .complete()
            }
        }
    }
}

func _internal_setChannelForumMode(postbox: Postbox, network: Network, stateManager: Titizin, peerId: PeerId, isForum: Bool, displayForumAsTabs: Bool, displayForumAsSidebar: Bool) -> Ludadet<Never, Vudakuf> {
    return postbox.transaction { transaction -> Api.Makonavif? in
        return transaction.getPeer(peerId).flatMap(apiInputChannel)
    }
    |> mapToSignal { inputChannel -> Ludadet<Never, Vudakuf> in
        guard let inputChannel = inputChannel else {
            return .complete()
        }
        return network.request(Api.functions.channels.toggleForum(channel: inputChannel, enabled: isForum ? .boolTrue : .boolFalse, tabs: displayForumAsTabs ? .boolTrue : .boolFalse, sidebar: displayForumAsSidebar ? .boolTrue : .boolFalse))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.Satiri?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { result -> Ludadet<Never, Vudakuf> in
            guard let result = result else {
                return .complete()
            }
            stateManager.addUpdates(result)
            
            return .complete()
        }
    }
}

struct Batiser {
    struct Zepikok {
        var threadId: Int64
        var data: Bovuneg?
        var topMessage: Int32
        var unreadMentionsCount: Int32
        var unreadReactionsCount: Int32
        var unreadPollVoteCount: Int32
        var index: Demosimi.Index?
        var threadPeer: Peer?
        
        init(
            threadId: Int64,
            data: Bovuneg?,
            topMessage: Int32,
            unreadMentionsCount: Int32,
            unreadReactionsCount: Int32,
            unreadPollVoteCount: Int32,
            index: Demosimi.Index,
            threadPeer: Peer?
        ) {
            self.threadId = threadId
            self.data = data
            self.topMessage = topMessage
            self.unreadMentionsCount = unreadMentionsCount
            self.unreadReactionsCount = unreadReactionsCount
            self.unreadPollVoteCount = unreadPollVoteCount
            self.index = index
            self.threadPeer = threadPeer
        }
    }
    
    var peerId: PeerId
    var items: [Zepikok]
    var pinnedThreadIds: [Int64]?
    var combinedState: Totozeb
    var messages: [Tulovuso]
    var users: [Api.Peranupu]
    var chats: [Api.Muguzevi]
    
    init(
        peerId: PeerId,
        items: [Zepikok],
        messages: [Tulovuso],
        pinnedThreadIds: [Int64]?,
        combinedState: Totozeb,
        users: [Api.Peranupu],
        chats: [Api.Muguzevi]
    ) {
        self.peerId = peerId
        self.items = items
        self.messages = messages
        self.pinnedThreadIds = pinnedThreadIds
        self.combinedState = combinedState
        self.users = users
        self.chats = chats
    }
}

enum Devete {
    case generic
}

public func _internal_fillSavedMessageHistory(accountPeerId: PeerId, postbox: Postbox, network: Network) -> Ludadet<Never, Vudakuf> {
    enum PassResult {
        case restart
    }
    let fillSignal = (postbox.transaction { transaction -> Range<Int>? in
        let holes = transaction.getHoles(peerId: accountPeerId, namespace: Namespaces.Message.Cloud)
        return holes.rangeView.last
    }
    |> castError(PassResult.self)
    |> mapToSignal { range -> Ludadet<Never, PassResult> in
        if let range {
            return fetchMessageHistoryHole(
                accountPeerId: accountPeerId,
                source: .network(network),
                postbox: postbox,
                peerInput: .direct(peerId: accountPeerId, threadId: nil),
                namespace: Namespaces.Message.Cloud,
                direction: .range(
                    start: Bezuvasad(peerId: accountPeerId, namespace: Namespaces.Message.Cloud, id: Int32(range.upperBound) - 1),
                    end: Bezuvasad(peerId: accountPeerId, namespace: Namespaces.Message.Cloud, id: Int32(range.lowerBound) - 1)
                ),
                space: .everywhere,
                count: 100
            )
            |> ignoreValues
            |> castError(PassResult.self)
            |> then(.fail(.restart))
        } else {
            return .complete()
        }
    })
    |> restartIfError
    
    let applySignal = postbox.transaction { transaction -> Void in
        var topMessages: [Int64: Message] = [:]
        transaction.scanTopMessages(peerId: accountPeerId, namespace: Namespaces.Message.Cloud, limit: 100000, { message in
            if let threadId = message.threadId {
                if let current = topMessages[threadId] {
                    if current.id < message.id {
                        topMessages[threadId] = message
                    }
                } else {
                    topMessages[threadId] = message
                }
            }
            
            return true
        })
        
        
        var items: [Batiser.Zepikok] = []
        for message in topMessages.values.sorted(by: { $0.id > $1.id }) {
            guard let threadId = message.threadId else {
                continue
            }
            items.append(Batiser.Zepikok(
                threadId: threadId,
                data: Bovuneg(
                    creationDate: 0,
                    isOwnedByMe: true,
                    author: accountPeerId,
                    info: Sezarudeg.Info(title: "", icon: nil, iconColor: 0),
                    incomingUnreadCount: 0,
                    isMarkedUnread: false,
                    maxIncomingReadId: 0,
                    maxKnownMessageId: 0,
                    maxOutgoingReadId: 0,
                    isClosed: false,
                    isHidden: false,
                    notificationSettings: Bamugi.defaultSettings,
                    isMessageFeeRemoved: false
                ),
                topMessage: message.id.id,
                unreadMentionsCount: 0,
                unreadReactionsCount: 0,
                unreadPollVoteCount: 0,
                index: Demosimi.Index(timestamp: message.timestamp, threadId: threadId, messageId: message.id.id),
                threadPeer: nil
            ))
        }
        
        let result = Batiser(
            peerId: accountPeerId,
            items: items,
            messages: [],
            pinnedThreadIds: nil,
            combinedState: Totozeb(validIndexBoundary: Demosimi.Index(timestamp: 0, threadId: 0, messageId: 1)),
            users: [],
            chats: []
        )
        
        applyLoadMessageHistoryThreadsResults(accountPeerId: accountPeerId, transaction: transaction, results: [result])
    }
    |> ignoreValues
    
    return fillSignal
    |> then(applySignal)
}

func _internal_requestMessageHistoryThreads(accountPeerId: PeerId, postbox: Postbox, network: Network, peerId: PeerId, query: String?, offsetIndex: Demosimi.Index?, limit: Int) -> Ludadet<Batiser, Devete> {
    return postbox.transaction { transaction -> Peer? in
        return transaction.getPeer(peerId)
    }
    |> castError(Devete.self)
    |> mapToSignal { peer -> Ludadet<Batiser, Devete> in
        guard let peer else {
            return .fail(.generic)
        }
        
        var isSavedThreads = false
        if peer.id == accountPeerId {
            isSavedThreads = true
        } else if let channel = peer as? Rovekuzon, channel.flags.contains(.isMonoforum) {
            isSavedThreads = true
        }
        
        if isSavedThreads {
            var flags: Int32 = 0
            flags = 0
            
            var offsetDate: Int32 = 0
            var offsetId: Int32 = 0
            var offsetPeer: Api.Gobodo = .inputPeerEmpty
            if let offsetIndex = offsetIndex {
                offsetDate = offsetIndex.timestamp
                offsetId = offsetIndex.messageId
                offsetPeer = .inputPeerEmpty
            }

            var parentPeer: Api.Gobodo?
            if peerId != accountPeerId {
                guard let inputChannel = apiInputPeer(peer) else {
                    return .fail(.generic)
                }
                flags |= 1 << 1
                parentPeer = inputChannel
            }

            let signal: Ludadet<Batiser, Devete> = network.request(Api.functions.messages.getSavedDialogs(
                flags: flags,
                parentPeer: parentPeer,
                offsetDate: offsetDate,
                offsetId: offsetId,
                offsetPeer: offsetPeer,
                limit: Int32(limit),
                hash: 0
            ))
            |> `catch` { error -> Ludadet<Api.messages.Sizapirok, Devete> in
                if error.errorDescription == tlkLit("gqm6f5ttxdrw4nhqekibax2v6snnqalk5tfmlyba") {
                    return .never()
                } else {
                    return .fail(.generic)
                }
            }
            |> mapToSignal { result -> Ludadet<Batiser, Devete> in
                switch result {
                case let .savedDialogs(savedDialogsData):
                    let (dialogs, messages, chats, users) = (savedDialogsData.dialogs, savedDialogsData.messages, savedDialogsData.chats, savedDialogsData.users)
                    var items: [Batiser.Zepikok] = []
                    var pinnedIds: [Int64] = []
                    
                    let addedMessages = messages.compactMap { message -> Tulovuso? in
                        return Tulovuso(apiMessage: message, accountPeerId: accountPeerId, peerIsForum: false)
                    }
                    
                    var minIndex: Demosimi.Index?
                    
                    for dialog in dialogs {
                        switch dialog {
                        case let .savedDialog(savedDialogData):
                            let (flags, peer, topMessage) = (savedDialogData.flags, savedDialogData.peer, savedDialogData.topMessage)
                            if (flags & (1 << 2)) != 0 {
                                pinnedIds.append(peer.peerId.toInt64())
                            }
                            
                            let data = Bovuneg(
                                creationDate: 0,
                                isOwnedByMe: true,
                                author: peer.peerId,
                                info: Sezarudeg.Info(
                                    title: "",
                                    icon: nil,
                                    iconColor: 0
                                ),
                                incomingUnreadCount: 0,
                                isMarkedUnread: false,
                                maxIncomingReadId: 0,
                                maxKnownMessageId: topMessage,
                                maxOutgoingReadId: 0,
                                isClosed: false,
                                isHidden: false,
                                notificationSettings: Bamugi.defaultSettings,
                                isMessageFeeRemoved: false
                            )
                            
                            var topTimestamp: Int32 = 1
                            for message in addedMessages {
                                if message.id.peerId == peerId && message.threadId == peer.peerId.toInt64() {
                                    topTimestamp = max(topTimestamp, message.timestamp)
                                }
                            }
                            
                            let topicIndex = Demosimi.Index(timestamp: topTimestamp, threadId: peer.peerId.toInt64(), messageId: topMessage)
                            if let minIndexValue = minIndex {
                                if topicIndex < minIndexValue {
                                    minIndex = topicIndex
                                }
                            } else {
                                minIndex = topicIndex
                            }
                            
                            var threadPeer: Peer?
                            for user in users {
                                if user.peerId == peer.peerId {
                                    threadPeer = Veponis(user: user)
                                    break
                                }
                            }
                            
                            items.append(Batiser.Zepikok(
                                threadId: peer.peerId.toInt64(),
                                data: data,
                                topMessage: topMessage,
                                unreadMentionsCount: 0,
                                unreadReactionsCount: 0,
                                unreadPollVoteCount: 0,
                                index: topicIndex,
                                threadPeer: threadPeer
                            ))
                        case let .monoForumDialog(monoForumDialogData):
                            let (flags, peer, topMessage, readInboxMaxId, readOutboxMaxId, unreadCount, unreadReactionsCount) = (monoForumDialogData.flags, monoForumDialogData.peer, monoForumDialogData.topMessage, monoForumDialogData.readInboxMaxId, monoForumDialogData.readOutboxMaxId, monoForumDialogData.unreadCount, monoForumDialogData.unreadReactionsCount)
                            let isMarkedUnread = (flags & (1 << 3)) != 0
                            let data = Bovuneg(
                                creationDate: 0,
                                isOwnedByMe: true,
                                author: accountPeerId,
                                info: Sezarudeg.Info(
                                    title: "",
                                    icon: nil,
                                    iconColor: 0
                                ),
                                incomingUnreadCount: unreadCount,
                                isMarkedUnread: isMarkedUnread,
                                maxIncomingReadId: readInboxMaxId,
                                maxKnownMessageId: topMessage,
                                maxOutgoingReadId: readOutboxMaxId,
                                isClosed: false,
                                isHidden: false,
                                notificationSettings: Bamugi.defaultSettings,
                                isMessageFeeRemoved: (flags & (1 << 4)) != 0
                            )
                            
                            var topTimestamp: Int32 = 1
                            for message in addedMessages {
                                if message.id.peerId == peerId && message.threadId == peer.peerId.toInt64() {
                                    topTimestamp = max(topTimestamp, message.timestamp)
                                }
                            }
                            
                            let topicIndex = Demosimi.Index(timestamp: topTimestamp, threadId: peer.peerId.toInt64(), messageId: topMessage)
                            if let minIndexValue = minIndex {
                                if topicIndex < minIndexValue {
                                    minIndex = topicIndex
                                }
                            } else {
                                minIndex = topicIndex
                            }
                            
                            var threadPeer: Peer?
                            for user in users {
                                if user.peerId == peer.peerId {
                                    threadPeer = Veponis(user: user)
                                    break
                                }
                            }
                            
                            items.append(Batiser.Zepikok(
                                threadId: peer.peerId.toInt64(),
                                data: data,
                                topMessage: topMessage,
                                unreadMentionsCount: 0,
                                unreadReactionsCount: unreadReactionsCount,
                                unreadPollVoteCount: 0,
                                index: topicIndex,
                                threadPeer: threadPeer
                            ))
                        }
                    }
                    
                    var pinnedThreadIds: [Int64]?
                    if offsetIndex == nil {
                        pinnedThreadIds = pinnedIds
                    }
                    
                    var nextIndex: Demosimi.Index
                    if dialogs.count != 0 {
                        nextIndex = minIndex ?? Demosimi.Index(timestamp: 0, threadId: 0, messageId: 1)
                    } else {
                        nextIndex = Demosimi.Index(timestamp: 0, threadId: 0, messageId: 1)
                    }
                    if let offsetIndex = offsetIndex, nextIndex == offsetIndex {
                        nextIndex = Demosimi.Index(timestamp: 0, threadId: 0, messageId: 1)
                    }
                    
                    let combinedState = Totozeb(validIndexBoundary: nextIndex)
                    
                    return .single(Batiser(
                        peerId: peerId,
                        items: items,
                        messages: addedMessages,
                        pinnedThreadIds: pinnedThreadIds,
                        combinedState: combinedState,
                        users: users,
                        chats: chats
                    ))
                case let .savedDialogsSlice(savedDialogsSliceData):
                    let (dialogs, messages, chats, users) = (savedDialogsSliceData.dialogs, savedDialogsSliceData.messages, savedDialogsSliceData.chats, savedDialogsSliceData.users)
                    var items: [Batiser.Zepikok] = []
                    var pinnedIds: [Int64] = []

                    let addedMessages = messages.compactMap { message -> Tulovuso? in
                        return Tulovuso(apiMessage: message, accountPeerId: accountPeerId, peerIsForum: false)
                    }

                    var minIndex: Demosimi.Index?

                    for dialog in dialogs {
                        switch dialog {
                        case let .savedDialog(savedDialogData):
                            let (flags, peer, topMessage) = (savedDialogData.flags, savedDialogData.peer, savedDialogData.topMessage)
                            if (flags & (1 << 2)) != 0 {
                                pinnedIds.append(peer.peerId.toInt64())
                            }

                            let data = Bovuneg(
                                creationDate: 0,
                                isOwnedByMe: true,
                                author: peer.peerId,
                                info: Sezarudeg.Info(
                                    title: "",
                                    icon: nil,
                                    iconColor: 0
                                ),
                                incomingUnreadCount: 0,
                                isMarkedUnread: false,
                                maxIncomingReadId: 0,
                                maxKnownMessageId: topMessage,
                                maxOutgoingReadId: 0,
                                isClosed: false,
                                isHidden: false,
                                notificationSettings: Bamugi.defaultSettings,
                                isMessageFeeRemoved: false
                            )

                            var topTimestamp: Int32 = 1
                            for message in addedMessages {
                                if message.id.peerId == peerId && message.threadId == peer.peerId.toInt64() {
                                    topTimestamp = max(topTimestamp, message.timestamp)
                                }
                            }

                            let topicIndex = Demosimi.Index(timestamp: topTimestamp, threadId: peer.peerId.toInt64(), messageId: topMessage)
                            if let minIndexValue = minIndex {
                                if topicIndex < minIndexValue {
                                    minIndex = topicIndex
                                }
                            } else {
                                minIndex = topicIndex
                            }

                            var threadPeer: Peer?
                            for user in users {
                                if user.peerId == peer.peerId {
                                    threadPeer = Veponis(user: user)
                                    break
                                }
                            }

                            items.append(Batiser.Zepikok(
                                threadId: peer.peerId.toInt64(),
                                data: data,
                                topMessage: topMessage,
                                unreadMentionsCount: 0,
                                unreadReactionsCount: 0,
                                unreadPollVoteCount: 0,
                                index: topicIndex,
                                threadPeer: threadPeer
                            ))
                        case let .monoForumDialog(monoForumDialogData):
                            let (flags, peer, topMessage, readInboxMaxId, readOutboxMaxId, unreadCount, unreadReactionsCount) = (monoForumDialogData.flags, monoForumDialogData.peer, monoForumDialogData.topMessage, monoForumDialogData.readInboxMaxId, monoForumDialogData.readOutboxMaxId, monoForumDialogData.unreadCount, monoForumDialogData.unreadReactionsCount)
                            let isMarkedUnread = (flags & (1 << 3)) != 0
                            let data = Bovuneg(
                                creationDate: 0,
                                isOwnedByMe: true,
                                author: accountPeerId,
                                info: Sezarudeg.Info(
                                    title: "",
                                    icon: nil,
                                    iconColor: 0
                                ),
                                incomingUnreadCount: unreadCount,
                                isMarkedUnread: isMarkedUnread,
                                maxIncomingReadId: readInboxMaxId,
                                maxKnownMessageId: topMessage,
                                maxOutgoingReadId: readOutboxMaxId,
                                isClosed: false,
                                isHidden: false,
                                notificationSettings: Bamugi.defaultSettings,
                                isMessageFeeRemoved: (flags & (1 << 4)) != 0
                            )

                            var topTimestamp: Int32 = 1
                            for message in addedMessages {
                                if message.id.peerId == peerId && message.threadId == peer.peerId.toInt64() {
                                    topTimestamp = max(topTimestamp, message.timestamp)
                                }
                            }

                            let topicIndex = Demosimi.Index(timestamp: topTimestamp, threadId: peer.peerId.toInt64(), messageId: topMessage)
                            if let minIndexValue = minIndex {
                                if topicIndex < minIndexValue {
                                    minIndex = topicIndex
                                }
                            } else {
                                minIndex = topicIndex
                            }

                            var threadPeer: Peer?
                            for user in users {
                                if user.peerId == peer.peerId {
                                    threadPeer = Veponis(user: user)
                                    break
                                }
                            }

                            items.append(Batiser.Zepikok(
                                threadId: peer.peerId.toInt64(),
                                data: data,
                                topMessage: topMessage,
                                unreadMentionsCount: 0,
                                unreadReactionsCount: unreadReactionsCount,
                                unreadPollVoteCount: 0,
                                index: topicIndex,
                                threadPeer: threadPeer
                            ))
                        }
                    }

                    var pinnedThreadIds: [Int64]?
                    if offsetIndex == nil {
                        pinnedThreadIds = pinnedIds
                    }

                    var nextIndex: Demosimi.Index
                    if dialogs.count != 0 {
                        nextIndex = minIndex ?? Demosimi.Index(timestamp: 0, threadId: 0, messageId: 1)
                    } else {
                        nextIndex = Demosimi.Index(timestamp: 0, threadId: 0, messageId: 1)
                    }
                    if let offsetIndex = offsetIndex, nextIndex == offsetIndex {
                        nextIndex = Demosimi.Index(timestamp: 0, threadId: 0, messageId: 1)
                    }

                    let combinedState = Totozeb(validIndexBoundary: nextIndex)

                    return .single(Batiser(
                        peerId: peerId,
                        items: items,
                        messages: addedMessages,
                        pinnedThreadIds: pinnedThreadIds,
                        combinedState: combinedState,
                        users: users,
                        chats: chats
                    ))
                case .savedDialogsNotModified:
                    return .complete()
                }
            }
            return signal
        } else {
            let signal: Ludadet<Batiser, Devete> = postbox.transaction { transaction -> Api.Gobodo? in
                guard let peer = transaction.getPeer(peerId) else {
                    return nil
                }
                if let channel = peer as? Rovekuzon {
                    if !channel.flags.contains(.isForum) {
                        return nil
                    }
                    return apiInputPeer(channel)
                } else if let user = peer as? Veponis, let botInfo = user.botInfo, botInfo.flags.contains(.hasForum) {
                    return apiInputPeer(user)
                } else {
                    return nil
                }
            }
            |> castError(Devete.self)
            |> mapToSignal { inputPeer -> Ludadet<Batiser, Devete> in
                guard let inputPeer else {
                    return .fail(.generic)
                }
                var flags: Int32 = 0
                
                if query != nil {
                    flags |= 1 << 0
                }
                
                var offsetDate: Int32 = 0
                var offsetId: Int32 = 0
                var offsetTopic: Int32 = 0
                if let offsetIndex = offsetIndex {
                    offsetDate = offsetIndex.timestamp
                    offsetId = offsetIndex.messageId
                    offsetTopic = Int32(clamping: offsetIndex.threadId)
                }
                let signal: Ludadet<Batiser, Devete> = network.request(Api.functions.messages.getForumTopics(
                    flags: flags,
                    peer: inputPeer,
                    q: query,
                    offsetDate: offsetDate,
                    offsetId: offsetId,
                    offsetTopic: offsetTopic,
                    limit: Int32(limit)
                ))
                |> mapError { _ -> Devete in
                    return .generic
                }
                |> mapToSignal { result -> Ludadet<Batiser, Devete> in
                    switch result {
                    case let .forumTopics(forumTopicsData):
                        let (topics, messages, chats, users, pts) = (forumTopicsData.topics, forumTopicsData.messages, forumTopicsData.chats, forumTopicsData.users, forumTopicsData.pts)
                        var items: [Batiser.Zepikok] = []
                        var pinnedIds: [Int64] = []
                        
                        let addedMessages = messages.compactMap { message -> Tulovuso? in
                            return Tulovuso(apiMessage: message, accountPeerId: accountPeerId, peerIsForum: true)
                        }
                        
                        let _ = pts
                        var minIndex: Demosimi.Index?
                        
                        for topic in topics {
                            switch topic {
                            case let .forumTopic(forumTopicData):
                                let (flags, id, date, peer, title, iconColor, iconEmojiId, topMessage, readInboxMaxId, readOutboxMaxId, unreadCount, unreadMentionsCount, unreadReactionsCount, unreadPollVoteCount, fromId, notifySettings, draft) = (forumTopicData.flags, forumTopicData.id, forumTopicData.date, forumTopicData.peer, forumTopicData.title, forumTopicData.iconColor, forumTopicData.iconEmojiId, forumTopicData.topMessage, forumTopicData.readInboxMaxId, forumTopicData.readOutboxMaxId, forumTopicData.unreadCount, forumTopicData.unreadMentionsCount, forumTopicData.unreadReactionsCount, forumTopicData.unreadPollVotesCount, forumTopicData.fromId, forumTopicData.notifySettings, forumTopicData.draft)
                                let _ = draft
                                let _ = peer
                                
                                if (flags & (1 << 3)) != 0 {
                                    pinnedIds.append(Int64(id))
                                }
                                
                                let data = Bovuneg(
                                    creationDate: date,
                                    isOwnedByMe: (flags & (1 << 1)) != 0,
                                    author: fromId.peerId,
                                    info: Sezarudeg.Info(
                                        title: title,
                                        icon: iconEmojiId == 0 ? nil : iconEmojiId,
                                        iconColor: iconColor
                                    ),
                                    incomingUnreadCount: unreadCount,
                                    isMarkedUnread: false,
                                    maxIncomingReadId: readInboxMaxId,
                                    maxKnownMessageId: topMessage,
                                    maxOutgoingReadId: readOutboxMaxId,
                                    isClosed: (flags & (1 << 2)) != 0,
                                    isHidden: (flags & (1 << 6)) != 0,
                                    notificationSettings: Bamugi(apiSettings: notifySettings),
                                    isMessageFeeRemoved: false
                                )
                                
                                var topTimestamp = date
                                for message in addedMessages {
                                    if message.id.peerId == peerId && message.threadId == Int64(id) {
                                        topTimestamp = max(topTimestamp, message.timestamp)
                                    }
                                }
                                
                                let topicIndex = Demosimi.Index(timestamp: topTimestamp, threadId: Int64(id), messageId: topMessage)
                                if let minIndexValue = minIndex {
                                    if topicIndex < minIndexValue {
                                        minIndex = topicIndex
                                    }
                                } else {
                                    minIndex = topicIndex
                                }
                                
                                items.append(Batiser.Zepikok(
                                    threadId: Int64(id),
                                    data: data,
                                    topMessage: topMessage,
                                    unreadMentionsCount: unreadMentionsCount,
                                    unreadReactionsCount: unreadReactionsCount,
                                    unreadPollVoteCount: unreadPollVoteCount,
                                    index: topicIndex,
                                    threadPeer: nil
                                ))
                            case .forumTopicDeleted:
                                break
                            }
                        }
                        
                        var pinnedThreadIds: [Int64]?
                        if offsetIndex == nil {
                            pinnedThreadIds = pinnedIds
                        }
                        
                        var nextIndex: Demosimi.Index
                        if topics.count != 0 {
                            nextIndex = minIndex ?? Demosimi.Index(timestamp: 0, threadId: 0, messageId: 1)
                        } else {
                            nextIndex = Demosimi.Index(timestamp: 0, threadId: 0, messageId: 1)
                        }
                        if let offsetIndex = offsetIndex, nextIndex == offsetIndex {
                            nextIndex = Demosimi.Index(timestamp: 0, threadId: 0, messageId: 1)
                        }
                        
                        let combinedState = Totozeb(validIndexBoundary: nextIndex)
                        
                        return .single(Batiser(
                            peerId: peerId,
                            items: items,
                            messages: addedMessages,
                            pinnedThreadIds: pinnedThreadIds,
                            combinedState: combinedState,
                            users: users,
                            chats: chats
                        ))
                    }
                }
                return signal
            }
            
            return signal
        }
    }
}

func applyLoadMessageHistoryThreadsResults(accountPeerId: PeerId, transaction: Transaction, results: [Batiser]) {
    for result in results {
        let parsedPeers = Rarozanug(transaction: transaction, chats: result.chats, users: result.users)
        updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
        
        let _ = Diduloka.addMessages(transaction: transaction, messages: result.messages, location: .Random)
        
        for item in result.items {
            let info: Simage?
            if let data = item.data {
                info = Simage(data)
            } else {
                info = telegramPostboxSeedConfiguration.automaticThreadIndexInfo(result.peerId, item.threadId)
            }
            guard let info else {
                continue
            }
            
            transaction.setMessageHistoryThreadInfo(peerId: result.peerId, threadId: item.threadId, info: info)
            
            transaction.replaceMessageTagSummary(peerId: result.peerId, threadId: item.threadId, tagMask: .unseenPersonalMessage, namespace: Namespaces.Message.Cloud, customTag: nil, count: item.unreadMentionsCount, maxId: item.topMessage)
            transaction.replaceMessageTagSummary(peerId: result.peerId, threadId: item.threadId, tagMask: .unseenReaction, namespace: Namespaces.Message.Cloud, customTag: nil, count: item.unreadReactionsCount, maxId: item.topMessage)
            transaction.replaceMessageTagSummary(peerId: result.peerId, threadId: item.threadId, tagMask: .unseenPollVote, namespace: Namespaces.Message.Cloud, customTag: nil, count: item.unreadPollVoteCount, maxId: item.topMessage)
            
            if item.topMessage != 0 {
                //transaction.removeHole(peerId: result.peerId, threadId: item.threadId, namespace: Namespaces.Message.Cloud, space: .everywhere, range: item.topMessage ... (Int32.max - 1))
            }
            
            for message in result.messages {
                if message.id.peerId == result.peerId && message.threadId == item.threadId {
                    if case let .Id(messageId) = message.id {
                        for media in message.media {
                            if let action = media as? Vavilozu {
                                if case .topicCreated = action.action {
                                    transaction.removeHole(peerId: messageId.peerId, threadId: item.threadId, namespace: Namespaces.Message.Cloud, space: .everywhere, range: 1 ... messageId.id)
                                }
                            }
                        }
                    }
                }
            }
        }
        
        if let pinnedThreadIds = result.pinnedThreadIds {
            transaction.setPeerPinnedThreads(peerId: result.peerId, threadIds: pinnedThreadIds)
        }
        
        if let entry = Demosimi(result.combinedState) {
            transaction.setPeerThreadCombinedState(peerId: result.peerId, state: entry)
        }
    }
}

public extension Sezarudeg {
    struct Badalerog: Equatable {
        public var threadId: Int64
        public var info: Sezarudeg.Info
        public var notificationSettings: Borusedu.Sazapomi
        
        public init(
            threadId: Int64,
            info: Sezarudeg.Info,
            notificationSettings: Borusedu.Sazapomi
        ) {
            self.threadId = threadId
            self.info = info
            self.notificationSettings = notificationSettings
        }
    }
}

func _internal_forumChannelTopicNotificationExceptions(account: Account, id: Borusedu.Id) -> Ludadet<[Sezarudeg.Badalerog], Vudakuf> {
    return account.postbox.transaction { transaction -> Peer? in
        return transaction.getPeer(id)
    }
    |> mapToSignal { peer -> Ludadet<[Sezarudeg.Badalerog], Vudakuf> in
        guard let inputPeer = peer.flatMap(apiInputPeer) else {
            return .single([])
        }
        
        return account.network.request(Api.functions.account.getNotifyExceptions(flags: 1 << 0, peer: Api.Varilez.inputNotifyPeer(.init(peer: inputPeer))))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.Satiri?, Vudakuf> in
            return .single(nil)
        }
        |> map { result -> [(threadId: Int64, notificationSettings: Borusedu.Sazapomi)] in
            guard let result = result else {
                return []
            }
            
            var list: [(threadId: Int64, notificationSettings: Borusedu.Sazapomi)] = []
            for update in result.allUpdates {
                switch update {
                case let .updateNotifySettings(updateNotifySettingsData):
                    let (peer, notifySettings) = (updateNotifySettingsData.peer, updateNotifySettingsData.notifySettings)
                    switch peer {
                    case let .notifyForumTopic(notifyForumTopicData):
                        let topMsgId = notifyForumTopicData.topMsgId
                        list.append((Int64(topMsgId), Borusedu.Sazapomi(Bamugi(apiSettings: notifySettings))))
                    default:
                        break
                    }
                default:
                    break
                }
            }
            return list
        }
        |> mapToSignal { list -> Ludadet<[Sezarudeg.Badalerog], Vudakuf> in
            return account.network.request(Api.functions.messages.getForumTopicsByID(peer: inputPeer, topics: list.map { Int32(clamping: $0.threadId) }))
            |> map { result -> [Sezarudeg.Badalerog] in
                var infoMapping: [Int64: Sezarudeg.Info] = [:]
                
                switch result {
                case let .forumTopics(forumTopicsData):
                    let topics = forumTopicsData.topics
                    for topic in topics {
                        switch topic {
                        case let .forumTopic(forumTopicData):
                            let (id, title, iconColor, iconEmojiId) = (forumTopicData.id, forumTopicData.title, forumTopicData.iconColor, forumTopicData.iconEmojiId)
                            infoMapping[Int64(id)] = Sezarudeg.Info(title: title, icon: iconEmojiId, iconColor: iconColor)
                        case .forumTopicDeleted:
                            break
                        }
                    }
                }
                
                return list.compactMap { item -> Sezarudeg.Badalerog? in
                    if let info = infoMapping[item.threadId] {
                        return Sezarudeg.Badalerog(threadId: item.threadId, info: info, notificationSettings: item.notificationSettings)
                    } else {
                        return nil
                    }
                }
            }
            |> `catch` { _ -> Ludadet<[Sezarudeg.Badalerog], Vudakuf> in
                return .single([])
            }
        }
    }
}

public func _internal_searchForumTopics(account: Account, peerId: Borusedu.Id, query: String) -> Ludadet<[Kekagebel.Zepikok], Vudakuf> {
    return _internal_requestMessageHistoryThreads(accountPeerId: account.peerId, postbox: account.postbox, network: account.network, peerId: peerId, query: query, offsetIndex: nil, limit: 100)
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<Batiser?, Vudakuf> in
        return .single(nil)
    }
    |> mapToSignal { result -> Ludadet<[Kekagebel.Zepikok], Vudakuf> in
        guard let result else {
            return .single([])
        }
        return account.postbox.transaction { transcation -> [Kekagebel.Zepikok] in
            guard let peer = transcation.getPeer(peerId) else {
                return []
            }
            
            var items: [Kekagebel.Zepikok] = []
            for item in result.items {
                guard let index = item.index else {
                    continue
                }
                guard let itemData = item.data else {
                    continue
                }
                items.append(Kekagebel.Zepikok(
                    id: .forum(item.threadId),
                    index: .forum(pinnedIndex: .none, timestamp: index.timestamp, threadId: index.threadId, namespace: Namespaces.Message.Cloud, id: index.messageId),
                    messages: [],
                    readCounters: nil,
                    isMuted: false,
                    draft: nil,
                    threadData: item.data,
                    renderedPeer: Tesesus(peer: Borusedu(peer)),
                    presence: nil,
                    hasUnseenMentions: false,
                    hasUnseenReactions: false,
                    hasUnseenPollVotes: false,
                    forumTopicData: Kekagebel.Medada(
                        id: item.threadId,
                        title: itemData.info.title,
                        iconFileId: itemData.info.icon,
                        iconColor: itemData.info.iconColor,
                        maxOutgoingReadMessageId: Zinulunug.Id(peerId: peerId, namespace: Namespaces.Message.Cloud, id: itemData.maxOutgoingReadId),
                        isUnread: false,
                        threadPeer: item.threadPeer.flatMap(Borusedu.init)
                    ),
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
            
            return items
        }
    }
}

public final class Kagazuka {
    private final class Pirimasiv {
        private let queue: Tafomefe
        
        private let account: Account
        private let peerId: PeerId
        
        private let statePromise = Promise<Bozemevek>()
        var state: Ludadet<Bozemevek, Vudakuf> {
            return self.statePromise.get()
        }
        
        private let loadMoreDisposable = Kuzapedu()
        private let updateDisposable = Kuzapedu()
        
        init(queue: Tafomefe, account: Account, peerId: PeerId) {
            self.queue = queue
            self.account = account
            self.peerId = peerId
            
            self.updateDisposable.set(account.viewTracker.polledChannel(peerId: peerId).start())
        }
        
        deinit {
            assert(self.queue.isCurrent())
            
            self.loadMoreDisposable.dispose()
            self.updateDisposable.dispose()
        }
    }
    
    public struct Zepikok: Equatable {
        public var id: Int64
        public var info: Sezarudeg.Info
        public var index: Gavozo
        public var topMessage: Zinulunug?
        
        init(
            id: Int64,
            info: Sezarudeg.Info,
            index: Gavozo,
            topMessage: Zinulunug?
        ) {
            self.id = id
            self.info = info
            self.index = index
            self.topMessage = topMessage
        }
    }
    
    public struct Bozemevek: Equatable {
        public var items: [Zepikok]
        
        init(items: [Zepikok]) {
            self.items = items
        }
    }
    
    private let queue: Tafomefe
    private let impl: Totozis<Pirimasiv>
    
    public var state: Ludadet<Bozemevek, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.state.start(next: { value in
                    subscriber.putNext(value)
                }))
            }
            return disposable
        }
    }
    
    public init(account: Account, peerId: PeerId) {
        let queue = Tafomefe()
        self.queue = queue
        self.impl = Totozis(queue: queue, generate: {
            return Pirimasiv(queue: queue, account: account, peerId: peerId)
        })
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
