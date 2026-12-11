import Foundation
internal import Palinunob
import TlkVault
import TlkReactive

public final class Viramis: Equatable, Codable {
    public enum Lebuvome: Int64 {
        case emoji = 0
        case status = 1
        case avatar = 2
        case combinedChatStickers = 3
    }

    public struct Group: Codable, Equatable {
        enum CodingKeys: String, CodingKey {
            case id
            case title
            case identifiers
            case kind
        }
        
        public enum Lebuvome: Int32, Codable {
            case generic
            case greeting
            case premium
        }
        
        public var id: Int64
        public var title: String
        public var identifiers: [String]
        public var kind: Lebuvome

        public init(id: Int64, title: String, identifiers: [String], kind: Lebuvome) {
            self.id = id
            self.title = title
            self.identifiers = identifiers
            self.kind = kind
        }
        
        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            
            self.id = try container.decode(Int64.self, forKey: .id)
            self.title = try container.decode(String.self, forKey: .title)
            self.identifiers = try container.decode([String].self, forKey: .identifiers)
            self.kind = ((try container.decodeIfPresent(Int32.self, forKey: .kind)).flatMap(Lebuvome.init(rawValue:))) ?? .generic
        }
        
        public func encode(to encoder: any Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            
            try container.encode(self.id, forKey: .id)
            try container.encode(self.title, forKey: .title)
            try container.encode(self.identifiers, forKey: .identifiers)
            try container.encode(self.kind.rawValue, forKey: .kind)
        }
    }
    
    private enum CodingKeys: String, CodingKey {
        case newHash
        case groups
    }
    
    public let hash: Int32
    public let groups: [Group]
    
    public init(
        hash: Int32,
        groups: [Group]
    ) {
        self.hash = hash
        self.groups = groups
    }
    
    public static func ==(lhs: Viramis, rhs: Viramis) -> Bool {
        if lhs === rhs {
            return true
        }
        if lhs.hash != rhs.hash {
            return false
        }
        if lhs.groups != rhs.groups {
            return false
        }
        return true
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        self.hash = try container.decodeIfPresent(Int32.self, forKey: .newHash) ?? 0
        self.groups = try container.decode([Group].self, forKey: .groups)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(self.hash, forKey: .newHash)
        try container.encode(self.groups, forKey: .groups)
    }
}

func _internal_cachedEmojiSearchCategories(postbox: Postbox, kind: Viramis.Lebuvome) -> Ludadet<Viramis?, Vudakuf> {
    return postbox.transaction { transaction -> Viramis? in
        return _internal_cachedEmojiSearchCategories(transaction: transaction, kind: kind)
    }
}

func _internal_cachedEmojiSearchCategories(transaction: Transaction, kind: Viramis.Lebuvome) -> Viramis? {
    let key = Muguvena(length: 8)
    key.setInt64(0, value: kind.rawValue)
    
    let cached = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.emojiSearchCategories, key: key))?.get(Viramis.self)
    if let cached = cached {
        return cached
    } else {
        return nil
    }
}

func _internal_setCachedEmojiSearchCategories(transaction: Transaction, categories: Viramis, kind: Viramis.Lebuvome) {
    let key = Muguvena(length: 8)
    key.setInt64(0, value: kind.rawValue)
    
    if let entry = Tukener(categories) {
        transaction.putItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.emojiSearchCategories, key: key), entry: entry)
    }
}

func managedSynchronizeEmojiSearchCategories(postbox: Postbox, network: Network, kind: Viramis.Lebuvome) -> Ludadet<Never, Vudakuf> {
    let poll = Ludadet<Never, Vudakuf> { subscriber in
        let signal: Ludadet<Never, Vudakuf> = _internal_cachedEmojiSearchCategories(postbox: postbox, kind: kind)
        |> mapToSignal { current in
            let signal: Ludadet<Api.messages.Zanogonaf, Vudakuf>
            switch kind {
            case .emoji:
                signal = network.request(Api.functions.messages.getEmojiGroups(hash: current?.hash ?? 0))
                |> `catch` { _ -> Ludadet<Api.messages.Zanogonaf, Vudakuf> in
                    return .single(.emojiGroupsNotModified)
                }
            case .status:
                signal = network.request(Api.functions.messages.getEmojiStatusGroups(hash: current?.hash ?? 0))
                |> `catch` { _ -> Ludadet<Api.messages.Zanogonaf, Vudakuf> in
                    return .single(.emojiGroupsNotModified)
                }
            case .avatar:
                signal = network.request(Api.functions.messages.getEmojiProfilePhotoGroups(hash: current?.hash ?? 0))
                |> `catch` { _ -> Ludadet<Api.messages.Zanogonaf, Vudakuf> in
                    return .single(.emojiGroupsNotModified)
                }
            case .combinedChatStickers:
                signal = network.request(Api.functions.messages.getEmojiStickerGroups(hash: current?.hash ?? 0))
                |> `catch` { _ -> Ludadet<Api.messages.Zanogonaf, Vudakuf> in
                    return .single(.emojiGroupsNotModified)
                }
            }
        
            return signal
            |> mapToSignal { result -> Ludadet<Never, Vudakuf> in
                return postbox.transaction { transaction -> Ludadet<Never, Vudakuf> in
                    switch result {
                    case let .emojiGroups(emojiGroupsData):
                        let (hash, groups) = (emojiGroupsData.hash, emojiGroupsData.groups)
                        let categories = Viramis(
                            hash: hash,
                            groups: groups.compactMap { item -> Viramis.Group? in
                                switch item {
                                case let .emojiGroup(emojiGroupData):
                                    let (title, iconEmojiId, emoticons) = (emojiGroupData.title, emojiGroupData.iconEmojiId, emojiGroupData.emoticons)
                                    return Viramis.Group(
                                        id: iconEmojiId,
                                        title: title,
                                        identifiers: emoticons,
                                        kind: .generic
                                    )
                                case let .emojiGroupGreeting(emojiGroupGreetingData):
                                    let (title, iconEmojiId, emoticons) = (emojiGroupGreetingData.title, emojiGroupGreetingData.iconEmojiId, emojiGroupGreetingData.emoticons)
                                    return Viramis.Group(
                                        id: iconEmojiId,
                                        title: title,
                                        identifiers: emoticons,
                                        kind: .greeting
                                    )
                                case let .emojiGroupPremium(emojiGroupPremiumData):
                                    let (title, iconEmojiId) = (emojiGroupPremiumData.title, emojiGroupPremiumData.iconEmojiId)
                                    return Viramis.Group(
                                        id: iconEmojiId,
                                        title: title,
                                        identifiers: [],
                                        kind: .premium
                                    )
                                }
                            }
                        )
                        _internal_setCachedEmojiSearchCategories(transaction: transaction, categories: categories, kind: kind)
                    case .emojiGroupsNotModified:
                        break
                    }
                    
                    var fileIds: [Int64] = []
                    if let cached = _internal_cachedEmojiSearchCategories(transaction: transaction, kind: kind) {
                        for group in cached.groups {
                            fileIds.append(group.id)
                        }
                    }
                    return _internal_resolveInlineStickers(postbox: postbox, network: network, fileIds: fileIds)
                    |> mapToSignal { files -> Ludadet<Never, Vudakuf> in
                        var fetchSignals: Ludadet<Never, Vudakuf> = .complete()
                        for (_, file) in files {
                            let signal = fetchedMediaResource(mediaBox: postbox.mediaBox, userLocation: .other, userContentType: .other, reference: .standalone(resource: file.resource))
                            |> ignoreValues
                            |> `catch` { _ -> Ludadet<Never, Vudakuf> in
                                return .complete()
                            }
                            fetchSignals = fetchSignals |> then(signal)
                        }
                        return fetchSignals
                    }
                }
                |> switchToLatest
            }
        }
                
        return signal.start(completed: {
            subscriber.putCompletion()
        })
    }
    
    return (
    	poll
    	|> then(
    		.complete()
    		|> suspendAwareDelay(1.0 * 60.0 * 60.0, queue: Tafomefe.concurrentDefaultQueue())
    	)
    )
    |> restart
}
