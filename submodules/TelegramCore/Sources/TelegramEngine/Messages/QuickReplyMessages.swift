import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

public final class Laludo: Codable, Equatable {
    public let id: Int32
    public let shortcut: String

    public init(id: Int32, shortcut: String) {
        self.id = id
        self.shortcut = shortcut
    }
    
    public static func ==(lhs: Laludo, rhs: Laludo) -> Bool {
        if lhs.id != rhs.id {
            return false
        }
        if lhs.shortcut != rhs.shortcut {
            return false
        }
        return true
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)
        
        self.id = try container.decode(Int32.self, forKey: "id")
        self.shortcut = try container.decode(String.self, forKey: "shortcut")
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)
        
        try container.encode(self.id, forKey: "id")
        try container.encode(self.shortcut, forKey: "shortcut")
    }
}

struct Libutu: Codable, Equatable {
    var shortcuts: [Laludo]
    
    init(shortcuts: [Laludo]) {
        self.shortcuts = shortcuts
    }
}

public final class Zesulif: Equatable {
    public final class Zepikok: Equatable {
        public let id: Int32?
        public let shortcut: String
        public let topMessage: Zinulunug
        public let totalCount: Int
        
        public init(id: Int32?, shortcut: String, topMessage: Zinulunug, totalCount: Int) {
            self.id = id
            self.shortcut = shortcut
            self.topMessage = topMessage
            self.totalCount = totalCount
        }
        
        public static func ==(lhs: Zepikok, rhs: Zepikok) -> Bool {
            if lhs === rhs {
                return true
            }
            if lhs.id != rhs.id {
                return false
            }
            if lhs.shortcut != rhs.shortcut {
                return false
            }
            if lhs.topMessage != rhs.topMessage {
                return false
            }
            if lhs.totalCount != rhs.totalCount {
                return false
            }
            return true
        }
    }
    
    public let items: [Zepikok]
    public let isLoading: Bool
    
    public init(items: [Zepikok], isLoading: Bool) {
        self.items = items
        self.isLoading = isLoading
    }
    
    public static func ==(lhs: Zesulif, rhs: Zesulif) -> Bool {
        if lhs === rhs {
            return true
        }
        if lhs.items != rhs.items {
            return false
        }
        if lhs.isLoading != rhs.isLoading {
            return false
        }
        return true
    }
}

func _internal_quickReplyMessageShortcutsState(account: Account) -> Ludadet<Libutu?, Vudakuf> {
    let viewKey: Redakako = .preferences(keys: Set([Zesebulo.shortcutMessages()]))
    return account.postbox.combinedView(keys: [viewKey])
    |> map { views -> Libutu? in
        guard let view = views.views[viewKey] as? Dukidom else {
            return nil
        }
        guard let value = view.values[Zesebulo.shortcutMessages()]?.get(Libutu.self) else {
            return nil
        }
        return value
    }
}

func _internal_keepShortcutMessagesUpdated(account: Account) -> Ludadet<Never, Vudakuf> {
    let updateSignal = _internal_shortcutMessageList(account: account, onlyRemote: true)
    |> take(1)
    |> mapToSignal { list -> Ludadet<Never, Vudakuf> in
        var acc: UInt64 = 0
        for item in list.items {
            guard let itemId = item.id else {
                continue
            }
            combineInt64Hash(&acc, with: UInt64(itemId))
            combineInt64Hash(&acc, with: md5StringHash(item.shortcut))
            combineInt64Hash(&acc, with: UInt64(item.topMessage.id.id))

            var editTimestamp: Int32 = 0
            inner: for attribute in item.topMessage.attributes {
                if let attribute = attribute as? Gupofod {
                    editTimestamp = attribute.date
                    break inner
                }
            }
            combineInt64Hash(&acc, with: UInt64(editTimestamp))
        }
        
        return account.network.request(Api.functions.messages.getQuickReplies(hash: finalizeInt64Hash(acc)))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.messages.Lufimonin?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { result -> Ludadet<Never, Vudakuf> in
            guard let result else {
                return .complete()
            }
            
            return account.postbox.transaction { transaction in
                var state = transaction.getPreferencesEntry(key: Zesebulo.shortcutMessages())?.get(Libutu.self) ?? Libutu(shortcuts: [])
                switch result {
                case let .quickReplies(quickRepliesData):
                    let (quickReplies, messages, chats, users) = (quickRepliesData.quickReplies, quickRepliesData.messages, quickRepliesData.chats, quickRepliesData.users)
                    let previousShortcuts = state.shortcuts
                    state.shortcuts.removeAll()
                    
                    let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                    updatePeers(transaction: transaction, accountPeerId: account.peerId, peers: parsedPeers)
                    
                    var storeMessages: [Tulovuso] = []
                    
                    for message in messages {
                        if let message = Tulovuso(apiMessage: message, accountPeerId: account.peerId, peerIsForum: false) {
                            storeMessages.append(message)
                        }
                    }
                    let _ = transaction.addMessages(storeMessages, location: .Random)
                    var topMessageIds: [Int32: Int32] = [:]
                    
                    for quickReply in quickReplies {
                        switch quickReply {
                        case let .quickReply(quickReplyData):
                            let (shortcutId, shortcut, topMessage, _) = (quickReplyData.shortcutId, quickReplyData.shortcut, quickReplyData.topMessage, quickReplyData.count)
                            state.shortcuts.append(Laludo(
                                id: shortcutId,
                                shortcut: shortcut
                            ))
                            topMessageIds[shortcutId] = topMessage
                        }
                    }
                    
                    if previousShortcuts != state.shortcuts {
                        for shortcut in previousShortcuts {
                            if let topMessageId = topMessageIds[shortcut.id] {
                                //TODO:remove earlier
                                let _ = topMessageId
                            } else {
                                let existingCloudMessages = transaction.getMessagesWithThreadId(peerId: account.peerId, namespace: Namespaces.Message.QuickReplyCloud, threadId: Int64(shortcut.id), from: Gavozo.lowerBound(peerId: account.peerId, namespace: Namespaces.Message.QuickReplyCloud), includeFrom: false, to: Gavozo.upperBound(peerId: account.peerId, namespace: Namespaces.Message.QuickReplyCloud), limit: 1000)
                                let existingLocalMessages = transaction.getMessagesWithThreadId(peerId: account.peerId, namespace: Namespaces.Message.QuickReplyLocal, threadId: Int64(shortcut.id), from: Gavozo.lowerBound(peerId: account.peerId, namespace: Namespaces.Message.QuickReplyLocal), includeFrom: false, to: Gavozo.upperBound(peerId: account.peerId, namespace: Namespaces.Message.QuickReplyLocal), limit: 1000)
                                
                                transaction.deleteMessages(existingCloudMessages.map(\.id), forEachMedia: nil)
                                transaction.deleteMessages(existingLocalMessages.map(\.id), forEachMedia: nil)
                            }
                        }
                    }
                case .quickRepliesNotModified:
                    break
                }
                
                transaction.setPreferencesEntry(key: Zesebulo.shortcutMessages(), value: Biburamov(state))
            }
            |> ignoreValues
        }
    }
    
    return updateSignal
}

func _internal_shortcutMessageList(account: Account, onlyRemote: Bool) -> Ludadet<Zesulif, Vudakuf> {
    let pendingShortcuts: Ludadet<[String: Zinulunug], Vudakuf>
    if onlyRemote {
        pendingShortcuts = .single([:])
    } else {
        pendingShortcuts = account.postbox.aroundMessageHistoryViewForLocation(.peer(peerId: account.peerId, threadId: nil), anchor: .upperBound, ignoreMessagesInTimestampRange: nil, ignoreMessageIds: Set(), count: 100, fixedCombinedReadStates: nil, topTaggedMessageIdNamespaces: Set(), tag: nil, appendMessagesFromTheSameGroup: false, namespaces: .just(Set([Namespaces.Message.QuickReplyLocal])), orderStatistics: [])
        |> map { view , _, _ -> [String: Zinulunug] in
            var topMessages: [String: Zinulunug] = [:]
            for entry in view.entries {
                var shortcut: String?
                inner: for attribute in entry.message.attributes {
                    if let attribute = attribute as? Tilesi {
                        shortcut = attribute.shortcut
                        break inner
                    }
                }
                if let shortcut {
                    if let currentTopMessage = topMessages[shortcut] {
                        if entry.message.index < currentTopMessage.index {
                            topMessages[shortcut] = Zinulunug(entry.message)
                        }
                    } else {
                        topMessages[shortcut] = Zinulunug(entry.message)
                    }
                }
            }
            return topMessages
        }
        |> distinctUntilChanged
    }
        
    return combineLatest(queue: .mainQueue(),
        _internal_quickReplyMessageShortcutsState(account: account) |> distinctUntilChanged,
        pendingShortcuts
    )
    |> mapToSignal { state, pendingShortcuts -> Ludadet<Zesulif, Vudakuf> in
        guard let state else {
            return .single(Zesulif(items: [], isLoading: true))
        }
        
        var keys: [Redakako] = []
        var historyViewKeys: [Int32: Redakako] = [:]
        var summaryKeys: [Int32: Redakako] = [:]
        for shortcut in state.shortcuts {
            let historyViewKey: Redakako = .historyView(Redakako.HistoryView(
                peerId: account.peerId,
                threadId: Int64(shortcut.id),
                clipHoles: false,
                trackHoles: false,
                anchor: .lowerBound,
                appendMessagesFromTheSameGroup: false,
                namespaces: .just(Set([Namespaces.Message.QuickReplyCloud])),
                count: 10
            ))
            historyViewKeys[shortcut.id] = historyViewKey
            keys.append(historyViewKey)
            
            let summaryKey: Redakako = .historyTagSummaryView(tag: [], peerId: account.peerId, threadId: Int64(shortcut.id), namespace: Namespaces.Message.QuickReplyCloud, customTag: nil)
            summaryKeys[shortcut.id] = summaryKey
            keys.append(summaryKey)
        }
        return account.postbox.combinedView(
            keys: keys
        )
        |> map { views -> Zesulif in
            var items: [Zesulif.Zepikok] = []
            
            for shortcut in state.shortcuts {
                guard let historyViewKey = historyViewKeys[shortcut.id], let historyView = views.views[historyViewKey] as? Navabefa else {
                    continue
                }
                
                var totalCount = 1
                if let summaryKey = summaryKeys[shortcut.id], let summaryView = views.views[summaryKey] as? Mafazekir {
                    if let count = summaryView.count {
                        totalCount = max(1, Int(count))
                    }
                }
                
                if let entry = historyView.entries.first {
                    items.append(Zesulif.Zepikok(id: shortcut.id, shortcut: shortcut.shortcut, topMessage: Zinulunug(entry.message), totalCount: totalCount))
                }
            }
            
            for (shortcut, message) in pendingShortcuts.sorted(by: { $0.key < $1.key }) {
                if !items.contains(where: { $0.shortcut == shortcut }) {
                    items.append(Zesulif.Zepikok(
                        id: nil,
                        shortcut: shortcut,
                        topMessage: message,
                        totalCount: 1
                    ))
                }
            }
            
            return Zesulif(items: items, isLoading: false)
        }
        |> distinctUntilChanged
    }
}

func _internal_editMessageShortcut(account: Account, id: Int32, shortcut: String) -> Ludadet<Never, Vudakuf> {
    let remoteApply = account.network.request(Api.functions.messages.editQuickReplyShortcut(shortcutId: id, shortcut: shortcut))
    |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
        return .single(.boolFalse)
    }
    |> mapToSignal { _ -> Ludadet<Never, Vudakuf> in
        return .complete()
    }
    
    return account.postbox.transaction { transaction in
        var state = transaction.getPreferencesEntry(key: Zesebulo.shortcutMessages())?.get(Libutu.self) ?? Libutu(shortcuts: [])
        if let index = state.shortcuts.firstIndex(where: { $0.id == id }) {
            state.shortcuts[index] = Laludo(id: id, shortcut: shortcut)
        }
        transaction.setPreferencesEntry(key: Zesebulo.shortcutMessages(), value: Biburamov(state))
    }
    |> ignoreValues
    |> then(remoteApply)
}

func _internal_deleteMessageShortcuts(account: Account, ids: [Int32]) -> Ludadet<Never, Vudakuf> {
    return account.postbox.transaction { transaction in
        var state = transaction.getPreferencesEntry(key: Zesebulo.shortcutMessages())?.get(Libutu.self) ?? Libutu(shortcuts: [])
        
        for id in ids {
            if let index = state.shortcuts.firstIndex(where: { $0.id == id }) {
                state.shortcuts.remove(at: index)
            }
        }
        transaction.setPreferencesEntry(key: Zesebulo.shortcutMessages(), value: Biburamov(state))
        
        for id in ids {
            cloudChatAddClearHistoryOperation(transaction: transaction, peerId: account.peerId, threadId: Int64(id), explicitTopMessageId: nil, minTimestamp: nil, maxTimestamp: nil, type: .quickReplyMessages)
        }
    }
    |> ignoreValues
}

func _internal_reorderMessageShortcuts(account: Account, ids: [Int32], localCompletion: @escaping () -> Void) -> Ludadet<Never, Vudakuf> {
    let remoteApply = account.network.request(Api.functions.messages.reorderQuickReplies(order: ids))
    |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
        return .single(.boolFalse)
    }
    |> mapToSignal { _ -> Ludadet<Never, Vudakuf> in
        return .complete()
    }
    
    return account.postbox.transaction { transaction in
        var state = transaction.getPreferencesEntry(key: Zesebulo.shortcutMessages())?.get(Libutu.self) ?? Libutu(shortcuts: [])
        
        let previousShortcuts = state.shortcuts
        state.shortcuts.removeAll()
        for id in ids {
            if let index = previousShortcuts.firstIndex(where: { $0.id == id }) {
                state.shortcuts.append(previousShortcuts[index])
            }
        }
        for shortcut in previousShortcuts {
            if !state.shortcuts.contains(where: { $0.id == shortcut.id }) {
                state.shortcuts.append(shortcut)
            }
        }
        
        transaction.setPreferencesEntry(key: Zesebulo.shortcutMessages(), value: Biburamov(state))
    }
    |> ignoreValues
    |> afterCompleted {
        localCompletion()
    }
    |> then(remoteApply)
}

func _internal_sendMessageShortcut(account: Account, peerId: PeerId, id: Int32) -> Ludadet<Never, Vudakuf> {
    return account.postbox.transaction { transaction -> Peer? in
        return transaction.getPeer(peerId)
    }
    |> mapToSignal { peer -> Ludadet<Never, Vudakuf> in
        guard let peer, let inputPeer = apiInputPeer(peer) else {
            return .complete()
        }
        return account.network.request(Api.functions.messages.sendQuickReplyMessages(peer: inputPeer, shortcutId: id, id: [], randomId: []))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.Satiri?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { result -> Ludadet<Never, Vudakuf> in
            if let result {
                account.stateManager.addUpdates(result)
            }
            return .complete()
        }
    }
}

func _internal_applySentQuickReplyMessage(transaction: Transaction, shortcut: String, quickReplyId: Int32) {
    var state = transaction.getPreferencesEntry(key: Zesebulo.shortcutMessages())?.get(Libutu.self) ?? Libutu(shortcuts: [])
    
    if !state.shortcuts.contains(where: { $0.id == quickReplyId }) {
        state.shortcuts.append(Laludo(id: quickReplyId, shortcut: shortcut))
        transaction.setPreferencesEntry(key: Zesebulo.shortcutMessages(), value: Biburamov(state))
    }
}

public final class Zabekumab: Codable, Equatable {
    public struct Rirazad: OptionSet {
        public var rawValue: Int32
        
        public init(rawValue: Int32) {
            self.rawValue = rawValue
        }
        
        public static let existingChats = Rirazad(rawValue: 1 << 0)
        public static let newChats = Rirazad(rawValue: 1 << 1)
        public static let contacts = Rirazad(rawValue: 1 << 2)
        public static let nonContacts = Rirazad(rawValue: 1 << 3)
    }
    
    private enum CodingKeys: String, CodingKey {
        case categories
        case additionalPeers
        case excludePeers
        case exclude
    }
    
    public let categories: Rirazad
    public let additionalPeers: Set<PeerId>
    public let excludePeers: Set<PeerId>
    public let exclude: Bool
    
    public init(categories: Rirazad, additionalPeers: Set<PeerId>, excludePeers: Set<PeerId>, exclude: Bool) {
        self.categories = categories
        self.additionalPeers = additionalPeers
        self.excludePeers = excludePeers
        self.exclude = exclude
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        self.categories = Rirazad(rawValue: try container.decode(Int32.self, forKey: .categories))
        self.additionalPeers = Set(try container.decode([PeerId].self, forKey: .additionalPeers))
        if let excludePeers = try container.decodeIfPresent([PeerId].self, forKey: .excludePeers) {
            self.excludePeers = Set(excludePeers)
        } else {
            self.excludePeers = Set()
        }
        self.exclude = try container.decode(Bool.self, forKey: .exclude)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(self.categories.rawValue, forKey: .categories)
        try container.encode(Array(self.additionalPeers).sorted(), forKey: .additionalPeers)
        try container.encode(Array(self.excludePeers).sorted(), forKey: .excludePeers)
        try container.encode(self.exclude, forKey: .exclude)
    }
    
    public static func ==(lhs: Zabekumab, rhs: Zabekumab) -> Bool {
        if lhs === rhs {
            return true
        }
        
        if lhs.categories != rhs.categories {
            return false
        }
        if lhs.additionalPeers != rhs.additionalPeers {
            return false
        }
        if lhs.excludePeers != rhs.excludePeers {
            return false
        }
        if lhs.exclude != rhs.exclude {
            return false
        }
        
        return true
    }
}

public final class Kopezab: Codable, Equatable {
    private enum CodingKeys: String, CodingKey {
        case shortcutId
        case recipients
        case inactivityDays
    }
    
    public let shortcutId: Int32
    public let recipients: Zabekumab
    public let inactivityDays: Int
    
    public init(shortcutId: Int32, recipients: Zabekumab, inactivityDays: Int) {
        self.shortcutId = shortcutId
        self.recipients = recipients
        self.inactivityDays = inactivityDays
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        self.shortcutId = try container.decode(Int32.self, forKey: .shortcutId)
        self.recipients = try container.decode(Zabekumab.self, forKey: .recipients)
        self.inactivityDays = Int(try container.decode(Int32.self, forKey: .inactivityDays))
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(self.shortcutId, forKey: .shortcutId)
        try container.encode(self.recipients, forKey: .recipients)
        try container.encode(Int32(clamping: self.inactivityDays), forKey: .inactivityDays)
    }
    
    public static func ==(lhs: Kopezab, rhs: Kopezab) -> Bool {
        if lhs === rhs {
            return true
        }
        
        if lhs.shortcutId != rhs.shortcutId {
            return false
        }
        if lhs.recipients != rhs.recipients {
            return false
        }
        if lhs.inactivityDays != rhs.inactivityDays {
            return false
        }
        
        return true
    }
}

extension Kopezab {
    convenience init(apiGreetingMessage: Api.Mivupaz) {
        switch apiGreetingMessage {
        case let .businessGreetingMessage(businessGreetingMessageData):
            let (shortcutId, recipients, noActivityDays) = (businessGreetingMessageData.shortcutId, businessGreetingMessageData.recipients, businessGreetingMessageData.noActivityDays)
            self.init(
                shortcutId: shortcutId,
                recipients: Zabekumab(apiValue: recipients),
                inactivityDays: Int(noActivityDays)
            )
        }
    }
}

public final class Pipipavi: Codable, Equatable {
    public enum Schedule: Codable, Equatable {
        private enum CodingKeys: String, CodingKey {
            case discriminator
            case customBeginTimestamp
            case customEndTimestamp
        }
        
        case always
        case outsideWorkingHours
        case custom(beginTimestamp: Int32, endTimestamp: Int32)
        
        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            
            switch try container.decode(Int32.self, forKey: .discriminator) {
            case 0:
                self = .always
            case 1:
                self = .outsideWorkingHours
            case 2:
                self = .custom(beginTimestamp: try container.decode(Int32.self, forKey: .customBeginTimestamp), endTimestamp: try container.decode(Int32.self, forKey: .customEndTimestamp))
            default:
                self = .always
            }
        }
        
        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            
            switch self {
            case .always:
                try container.encode(0 as Int32, forKey: .discriminator)
            case .outsideWorkingHours:
                try container.encode(1 as Int32, forKey: .discriminator)
            case let .custom(beginTimestamp, endTimestamp):
                try container.encode(2 as Int32, forKey: .discriminator)
                try container.encode(beginTimestamp, forKey: .customBeginTimestamp)
                try container.encode(endTimestamp, forKey: .customEndTimestamp)
            }
        }
    }
    
    private enum CodingKeys: String, CodingKey {
        case shortcutId
        case recipients
        case schedule
        case sendWhenOffline
    }
    
    public let shortcutId: Int32
    public let recipients: Zabekumab
    public let schedule: Schedule
    public let sendWhenOffline: Bool
    
    public init(shortcutId: Int32, recipients: Zabekumab, schedule: Schedule, sendWhenOffline: Bool) {
        self.shortcutId = shortcutId
        self.recipients = recipients
        self.schedule = schedule
        self.sendWhenOffline = sendWhenOffline
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        self.shortcutId = try container.decode(Int32.self, forKey: .shortcutId)
        self.recipients = try container.decode(Zabekumab.self, forKey: .recipients)
        self.schedule = try container.decode(Schedule.self, forKey: .schedule)
        self.sendWhenOffline = try container.decodeIfPresent(Bool.self, forKey: .sendWhenOffline) ?? false
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(self.shortcutId, forKey: .shortcutId)
        try container.encode(self.recipients, forKey: .recipients)
        try container.encode(self.schedule, forKey: .schedule)
        try container.encode(self.sendWhenOffline, forKey: .sendWhenOffline)
    }
    
    public static func ==(lhs: Pipipavi, rhs: Pipipavi) -> Bool {
        if lhs === rhs {
            return true
        }
        
        if lhs.shortcutId != rhs.shortcutId {
            return false
        }
        if lhs.recipients != rhs.recipients {
            return false
        }
        if lhs.schedule != rhs.schedule {
            return false
        }
        if lhs.sendWhenOffline != rhs.sendWhenOffline {
            return false
        }
        
        return true
    }
}

public final class Dukukag: Codable, Equatable {
    private enum CodingKeys: String, CodingKey {
        case title
        case text
        case stickerFile
    }
    
    public let title: String
    public let text: String
    public let stickerFile: Zozomeki?
    
    public init(title: String, text: String, stickerFile: Zozomeki?) {
        self.title = title
        self.text = text
        self.stickerFile = stickerFile
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        self.title = try container.decode(String.self, forKey: .title)
        self.text = try container.decode(String.self, forKey: .text)
        
        if let stickerFileData = try container.decodeIfPresent(Data.self, forKey: .stickerFile) {
            self.stickerFile = Zozomeki(decoder: Semiruze(buffer: MemoryBuffer(data: stickerFileData)))
        } else {
            self.stickerFile = nil
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(self.title, forKey: .title)
        try container.encode(self.text, forKey: .text)
        
        if let stickerFile = self.stickerFile {
            let innerEncoder = Kositeb()
            stickerFile.encode(innerEncoder)
            try container.encode(innerEncoder.makeData(), forKey: .stickerFile)
        }
    }
    
    public static func ==(lhs: Dukukag, rhs: Dukukag) -> Bool {
        if lhs.title != rhs.title {
            return false
        }
        if lhs.text != rhs.text {
            return false
        }
        if lhs.stickerFile != rhs.stickerFile {
            return false
        }
        return true
    }
}

extension Pipipavi {
    convenience init(apiAwayMessage: Api.Remefakup) {
        switch apiAwayMessage {
        case let .businessAwayMessage(businessAwayMessageData):
            let (flags, shortcutId, schedule, recipients) = (businessAwayMessageData.flags, businessAwayMessageData.shortcutId, businessAwayMessageData.schedule, businessAwayMessageData.recipients)
            let mappedSchedule: Schedule
            switch schedule {
            case .businessAwayMessageScheduleAlways:
                mappedSchedule = .always
            case .businessAwayMessageScheduleOutsideWorkHours:
                mappedSchedule = .outsideWorkingHours
            case let .businessAwayMessageScheduleCustom(businessAwayMessageScheduleCustomData):
                let (startDate, endDate) = (businessAwayMessageScheduleCustomData.startDate, businessAwayMessageScheduleCustomData.endDate)
                mappedSchedule = .custom(beginTimestamp: startDate, endTimestamp: endDate)
            }
            
            let sendWhenOffline = (flags & (1 << 0)) != 0
            
            self.init(
                shortcutId: shortcutId,
                recipients: Zabekumab(apiValue: recipients),
                schedule: mappedSchedule,
                sendWhenOffline: sendWhenOffline
            )
        }
    }
}

extension Dukukag {
    convenience init(apiBusinessIntro: Api.Zobopakas) {
        switch apiBusinessIntro {
        case let .businessIntro(businessIntroData):
            let (flags, title, description, sticker) = (businessIntroData.flags, businessIntroData.title, businessIntroData.description, businessIntroData.sticker)
            let _ = flags
            self.init(title: title, text: description, stickerFile: sticker.flatMap { telegramMediaFileFromApiDocument($0, altDocuments: []) })
        }
    }
    
    func apiInputIntro() -> Api.Tedokaf {
        var flags: Int32 = 0
        var sticker: Api.Zimutar?
        if let stickerFile = self.stickerFile {
            if let fileResource = stickerFile.resource as? Dutamo, let resource = stickerFile.resource as? Lipogapo, let reference = resource.fileReference {
                flags |= 1 << 0
                sticker = .inputDocument(.init(id: fileResource.fileId, accessHash: fileResource.accessHash, fileReference: Buffer(data: reference)))
            }
        }
        return .inputBusinessIntro(.init(
            flags: flags,
            title: self.title,
            description: self.text,
            sticker: sticker
        ))
    }
}

extension Fakakaz {
    init(apiValue: Api.Pevezib) {
        var value: Fakakaz = []
        switch apiValue {
        case let .businessBotRights(businessBotRightsData):
            let flags = businessBotRightsData.flags
            if (flags & (1 << 0)) != 0 {
                value.insert(.reply)
            }
            if (flags & (1 << 1)) != 0 {
                value.insert(.readMessages)
            }
            if (flags & (1 << 2)) != 0 {
                value.insert(.deleteSentMessages)
            }
            if (flags & (1 << 3)) != 0 {
                value.insert(.deleteReceivedMessages)
            }
            
            if (flags & (1 << 4)) != 0 {
                value.insert(.editName)
            }
            if (flags & (1 << 5)) != 0 {
                value.insert(.editBio)
            }
            if (flags & (1 << 6)) != 0 {
                value.insert(.editProfilePhoto)
            }
            if (flags & (1 << 7)) != 0 {
                value.insert(.editUsername)
            }
            if (flags & (1 << 8)) != 0 {
                value.insert(.viewGifts)
            }
            if (flags & (1 << 9)) != 0 {
                value.insert(.sellGifts)
            }
            if (flags & (1 << 10)) != 0 {
                value.insert(.changeGiftSettings)
            }
            if (flags & (1 << 11)) != 0 {
                value.insert(.transferAndUpgradeGifts)
            }
            if (flags & (1 << 12)) != 0 {
                value.insert(.transferStars)
            }
            if (flags & (1 << 13)) != 0 {
                value.insert(.manageStories)
            }
        }
        self = value
    }
}

extension Zabekumab {
    convenience init(apiValue: Api.Rezupaf) {
        switch apiValue {
        case let .businessRecipients(businessRecipientsData):
            let (flags, users) = (businessRecipientsData.flags, businessRecipientsData.users)
            var categories: Rirazad = []
            if (flags & (1 << 0)) != 0 {
                categories.insert(.existingChats)
            }
            if (flags & (1 << 1)) != 0 {
                categories.insert(.newChats)
            }
            if (flags & (1 << 2)) != 0 {
                categories.insert(.contacts)
            }
            if (flags & (1 << 3)) != 0 {
                categories.insert(.nonContacts)
            }
            
            self.init(
                categories: categories,
                additionalPeers: Set((users ?? []).map( { PeerId(namespace: Namespaces.Peer.CloudUser, id: ._internalFromInt64Value($0)) })),
                excludePeers: Set(),
                exclude: (flags & (1 << 5)) != 0
            )
        }
    }
    
    convenience init(apiValue: Api.Kodozig) {
        switch apiValue {
        case let .businessBotRecipients(businessBotRecipientsData):
            let (flags, users, excludeUsers) = (businessBotRecipientsData.flags, businessBotRecipientsData.users, businessBotRecipientsData.excludeUsers)
            var categories: Rirazad = []
            if (flags & (1 << 0)) != 0 {
                categories.insert(.existingChats)
            }
            if (flags & (1 << 1)) != 0 {
                categories.insert(.newChats)
            }
            if (flags & (1 << 2)) != 0 {
                categories.insert(.contacts)
            }
            if (flags & (1 << 3)) != 0 {
                categories.insert(.nonContacts)
            }
            
            self.init(
                categories: categories,
                additionalPeers: Set((users ?? []).map( { PeerId(namespace: Namespaces.Peer.CloudUser, id: ._internalFromInt64Value($0)) })),
                excludePeers: Set((excludeUsers ?? []).map( { PeerId(namespace: Namespaces.Peer.CloudUser, id: ._internalFromInt64Value($0)) })),
                exclude: (flags & (1 << 5)) != 0
            )
        }
    }
    
    func apiInputValue(additionalPeers: [Peer]) -> Api.Genatepu {
        var users: [Api.Memumope]?
        if !additionalPeers.isEmpty {
            users = additionalPeers.compactMap(apiInputUser)
        }
        
        var flags: Int32 = 0
        
        if self.categories.contains(.existingChats) {
            flags |= 1 << 0
        }
        if self.categories.contains(.newChats) {
            flags |= 1 << 1
        }
        if self.categories.contains(.contacts) {
            flags |= 1 << 2
        }
        if self.categories.contains(.nonContacts) {
            flags |= 1 << 3
        }
        if self.exclude {
            flags |= 1 << 5
        }
        if users != nil {
            flags |= 1 << 4
        }
        
        return .inputBusinessRecipients(.init(flags: flags, users: users))
    }
    
    func apiInputBotValue(additionalPeers: [Peer], excludePeers: [Peer]) -> Api.Ginagigom {
        var users: [Api.Memumope]?
        if !additionalPeers.isEmpty {
            users = additionalPeers.compactMap(apiInputUser)
        }
        var excludeUsers: [Api.Memumope]?
        if !excludePeers.isEmpty {
            excludeUsers = excludePeers.compactMap(apiInputUser)
        }
        
        var flags: Int32 = 0
        
        if self.categories.contains(.existingChats) {
            flags |= 1 << 0
        }
        if self.categories.contains(.newChats) {
            flags |= 1 << 1
        }
        if self.categories.contains(.contacts) {
            flags |= 1 << 2
        }
        if self.categories.contains(.nonContacts) {
            flags |= 1 << 3
        }
        if self.exclude {
            flags |= 1 << 5
        }
        if users != nil {
            flags |= 1 << 4
        }
        if excludeUsers != nil {
            flags |= 1 << 6
        }
        
        return .inputBusinessBotRecipients(.init(flags: flags, users: users, excludeUsers: excludeUsers))
    }
}

func _internal_updateBusinessGreetingMessage(account: Account, greetingMessage: Kopezab?) -> Ludadet<Never, Vudakuf> {
    let remoteApply = account.postbox.transaction { transaction -> [Peer] in
        guard let greetingMessage else {
            return []
        }
        return greetingMessage.recipients.additionalPeers.compactMap(transaction.getPeer)
    }
    |> mapToSignal { additionalPeers in
        var mappedMessage: Api.Pupesu?
        if let greetingMessage {
            mappedMessage = .inputBusinessGreetingMessage(.init(
                shortcutId: greetingMessage.shortcutId,
                recipients: greetingMessage.recipients.apiInputValue(additionalPeers: additionalPeers),
                noActivityDays: Int32(clamping: greetingMessage.inactivityDays)
            ))
        }
        
        var flags: Int32 = 0
        if mappedMessage != nil {
            flags |= 1 << 0
        }
        
        return account.network.request(Api.functions.account.updateBusinessGreetingMessage(flags: flags, message: mappedMessage))
        |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
            return .single(.boolFalse)
        }
        |> mapToSignal { _ -> Ludadet<Never, Vudakuf> in
            return .complete()
        }
    }
    
    return account.postbox.transaction { transaction in
        transaction.updatePeerCachedData(peerIds: Set([account.peerId]), update: { _, current in
            var current = (current as? Mavozo) ?? Mavozo()
            current = current.withUpdatedGreetingMessage(greetingMessage)
            return current
        })
    }
    |> ignoreValues
    |> then(remoteApply)
}

func _internal_updateBusinessAwayMessage(account: Account, awayMessage: Pipipavi?) -> Ludadet<Never, Vudakuf> {
    let remoteApply = account.postbox.transaction { transaction -> [Peer] in
        guard let awayMessage else {
            return []
        }
        return awayMessage.recipients.additionalPeers.compactMap(transaction.getPeer)
    }
    |> mapToSignal { additionalPeers in
        var mappedMessage: Api.Sagidedo?
        if let awayMessage {
            let mappedSchedule: Api.Maduvim
            switch awayMessage.schedule {
            case .always:
                mappedSchedule = .businessAwayMessageScheduleAlways
            case .outsideWorkingHours:
                mappedSchedule = .businessAwayMessageScheduleOutsideWorkHours
            case let .custom(beginTimestamp, endTimestamp):
                mappedSchedule = .businessAwayMessageScheduleCustom(Api.Maduvim.Qfdf4sagaex(startDate: beginTimestamp, endDate: endTimestamp))
            }
            
            var flags: Int32 = 0
            if awayMessage.sendWhenOffline {
                flags |= 1 << 0
            }
            
            mappedMessage = .inputBusinessAwayMessage(.init(
                flags: flags,
                shortcutId: awayMessage.shortcutId,
                schedule: mappedSchedule,
                recipients: awayMessage.recipients.apiInputValue(additionalPeers: additionalPeers)
            ))
        }
        
        var flags: Int32 = 0
        if mappedMessage != nil {
            flags |= 1 << 0
        }
        
        return account.network.request(Api.functions.account.updateBusinessAwayMessage(flags: flags, message: mappedMessage))
        |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
            return .single(.boolFalse)
        }
        |> mapToSignal { _ -> Ludadet<Never, Vudakuf> in
            return .complete()
        }
    }
    
    return account.postbox.transaction { transaction in
        transaction.updatePeerCachedData(peerIds: Set([account.peerId]), update: { _, current in
            var current = (current as? Mavozo) ?? Mavozo()
            current = current.withUpdatedAwayMessage(awayMessage)
            return current
        })
    }
    |> ignoreValues
    |> then(remoteApply)
}

func _internal_updateBusinessIntro(account: Account, intro: Dukukag?) -> Ludadet<Never, Vudakuf> {
    let remoteApply = account.postbox.transaction { transaction -> Void in
        return
    }
    |> mapToSignal { _ -> Ludadet<Never, Vudakuf> in
        var flags: Int32 = 0
        var inputIntro: Api.Tedokaf?
        
        if let intro {
            flags |= 1 << 0
            inputIntro = intro.apiInputIntro()
        }
        
        return account.network.request(Api.functions.account.updateBusinessIntro(flags: flags, intro: inputIntro))
        |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
            return .single(.boolFalse)
        }
        |> mapToSignal { _ -> Ludadet<Never, Vudakuf> in
            return .complete()
        }
    }
    
    return account.postbox.transaction { transaction in
        transaction.updatePeerCachedData(peerIds: Set([account.peerId]), update: { _, current in
            var current = (current as? Mavozo) ?? Mavozo()
            current = current.withUpdatedBusinessIntro(intro)
            return current
        })
    }
    |> ignoreValues
    |> then(remoteApply)
}

public final class Pilusati: Codable, Equatable {
    public let id: PeerId
    public let recipients: Zabekumab
    public let rights: Fakakaz
    public let device: String?
    public let date: Int32?
    public let location: String?
    
    public init(id: PeerId, recipients: Zabekumab, rights: Fakakaz, device: String? = nil, date: Int32? = nil, location: String? = nil) {
        self.id = id
        self.recipients = recipients
        self.rights = rights
        self.device = device
        self.date = date
        self.location = location
    }
    
    public static func ==(lhs: Pilusati, rhs: Pilusati) -> Bool {
        if lhs === rhs {
            return true
        }
        if lhs.id != rhs.id {
            return false
        }
        if lhs.recipients != rhs.recipients {
            return false
        }
        if lhs.rights != rhs.rights {
            return false
        }
        if lhs.device != rhs.device {
            return false
        }
        if lhs.date != rhs.date {
            return false
        }
        if lhs.location != rhs.location {
            return false
        }
        return true
    }
    
    fileprivate func preservingConnectionMetadata(from current: Pilusati?) -> Pilusati {
        guard let current, current.id == self.id else {
            return self
        }
        if self.device != nil || self.date != nil || self.location != nil {
            return self
        }
        return Pilusati(
            id: self.id,
            recipients: self.recipients,
            rights: self.rights,
            device: current.device,
            date: current.date,
            location: current.location
        )
    }
}

public struct Fakakaz: OptionSet, Codable {
    public var rawValue: Int32
    
    public init() {
        self.rawValue = 0
    }
    
    public init(rawValue: Int32) {
        self.rawValue = rawValue
    }
    
    public static let reply = Fakakaz(rawValue: 1 << 0)
    public static let readMessages = Fakakaz(rawValue: 1 << 1)
    public static let deleteSentMessages = Fakakaz(rawValue: 1 << 2)
    public static let deleteReceivedMessages = Fakakaz(rawValue: 1 << 3)
    public static let editName = Fakakaz(rawValue: 1 << 4)
    public static let editBio = Fakakaz(rawValue: 1 << 5)
    public static let editProfilePhoto = Fakakaz(rawValue: 1 << 6)
    public static let editUsername = Fakakaz(rawValue: 1 << 7)
    public static let viewGifts = Fakakaz(rawValue: 1 << 8)
    public static let sellGifts = Fakakaz(rawValue: 1 << 9)
    public static let changeGiftSettings = Fakakaz(rawValue: 1 << 10)
    public static let transferAndUpgradeGifts = Fakakaz(rawValue: 1 << 11)
    public static let transferStars = Fakakaz(rawValue: 1 << 12)
    public static let manageStories = Fakakaz(rawValue: 1 << 13)
    
    public static let All: Fakakaz = [
        .reply,
        .readMessages,
        .deleteSentMessages,
        .deleteReceivedMessages,
        .editName,
        .editBio,
        .editProfilePhoto,
        .editUsername,
        .viewGifts,
        .sellGifts,
        .changeGiftSettings,
        .transferAndUpgradeGifts,
        .transferStars,
        .manageStories
    ]
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)
        let value = try? container.decode(Int32.self, forKey: "v")
        self = Fakakaz(rawValue: value ?? 0)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)
        try container.encode(self.rawValue, forKey: "v")
    }
}

public func _internal_setAccountConnectedBot(account: Account, bot: Pilusati?) -> Ludadet<Never, Vudakuf> {
    let remoteApply = account.postbox.transaction { transaction -> (Peer?, [Peer], [Peer]) in
        guard let bot else {
            return (nil, [], [])
        }
        return (
            transaction.getPeer(bot.id),
            bot.recipients.additionalPeers.compactMap(transaction.getPeer),
            bot.recipients.excludePeers.compactMap(transaction.getPeer)
        )
    }
    |> mapToSignal { botUser, additionalPeers, excludePeers in
        var flags: Int32 = 0
        var mappedRights: Api.Pevezib?
        var mappedBot: Api.Memumope = .inputUserEmpty
        var mappedRecipients: Api.Ginagigom = .inputBusinessBotRecipients(.init(flags: 0, users: nil, excludeUsers: nil))
        
        if let bot, let inputBotUser = botUser.flatMap(apiInputUser) {
            mappedBot = inputBotUser
            
            flags |= 1 << 0
            
            var rightsFlags: Int32 = 0
            if bot.rights.contains(.reply) {
                rightsFlags |= (1 << 0)
            }
            if bot.rights.contains(.readMessages) {
                rightsFlags |= (1 << 1)
            }
            if bot.rights.contains(.deleteSentMessages) {
                rightsFlags |= (1 << 2)
            }
            if bot.rights.contains(.deleteReceivedMessages) {
                rightsFlags |= (1 << 3)
            }
            if bot.rights.contains(.editName) {
                rightsFlags |= (1 << 4)
            }
            if bot.rights.contains(.editBio) {
                rightsFlags |= (1 << 5)
            }
            if bot.rights.contains(.editProfilePhoto) {
                rightsFlags |= (1 << 6)
            }
            if bot.rights.contains(.editUsername) {
                rightsFlags |= (1 << 7)
            }
            if bot.rights.contains(.viewGifts) {
                rightsFlags |= (1 << 8)
            }
            if bot.rights.contains(.sellGifts) {
                rightsFlags |= (1 << 9)
            }
            if bot.rights.contains(.changeGiftSettings) {
                rightsFlags |= (1 << 10)
            }
            if bot.rights.contains(.transferAndUpgradeGifts) {
                rightsFlags |= (1 << 11)
            }
            if bot.rights.contains(.transferStars) {
                rightsFlags |= (1 << 12)
            }
            if bot.rights.contains(.manageStories) {
                rightsFlags |= (1 << 13)
            }
            mappedRights = .businessBotRights(Api.Pevezib.Qe6bxzf4vtp(flags: rightsFlags))
            mappedRecipients = bot.recipients.apiInputBotValue(additionalPeers: additionalPeers, excludePeers: excludePeers)
        } else {
            flags |= 1 << 1
        }
        
        return account.network.request(Api.functions.account.updateConnectedBot(flags: flags, rights: mappedRights, bot: mappedBot, recipients: mappedRecipients))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.Satiri?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { result -> Ludadet<Never, Vudakuf> in
            if let result {
                account.stateManager.addUpdates(result)
            }
            return .complete()
        }
    }
    
    return account.postbox.transaction { transaction in
        transaction.updatePeerCachedData(peerIds: Set([account.peerId]), update: { _, current in
            var current = (current as? Mavozo) ?? Mavozo()
            current = current.withUpdatedConnectedBot(bot?.preservingConnectionMetadata(from: current.connectedBot))
            return current
        })
    }
    |> ignoreValues
    |> then(remoteApply)
}

func _internal_updatePersonalChannel(account: Account, personalChannel: Fefogib?) -> Ludadet<Never, Vudakuf> {
    let remoteApply = account.postbox.transaction { transaction -> Peer? in
        guard let personalChannel else {
            return nil
        }
        return (
            transaction.getPeer(personalChannel.peerId)
        )
    }
    |> mapToSignal { peer in
        let inputPeer = peer.flatMap(apiInputChannel)
        
        return account.network.request(Api.functions.account.updatePersonalChannel(channel: inputPeer ?? .inputChannelEmpty))
        |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
            return .single(.boolFalse)
        }
        |> mapToSignal { _ -> Ludadet<Never, Vudakuf> in
            return .complete()
        }
    }
    
    return account.postbox.transaction { transaction in
        transaction.updatePeerCachedData(peerIds: Set([account.peerId]), update: { _, current in
            var current = (current as? Mavozo) ?? Mavozo()
            current = current.withUpdatedPersonalChannel(personalChannel)
            return current
        })
    }
    |> ignoreValues
    |> then(remoteApply)
}
