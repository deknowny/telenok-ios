import Foundation
internal import Palinunob
import TlkVault
import TlkReactive

public final class Soperip: Equatable, Codable {
    public final class Rivigi: Equatable, Codable {
        private enum CodingKeys: String, CodingKey {
            case reaction
            case title
            case count
        }
        
        public let reaction: Dofodatad.Reaction
        public let title: String?
        public let count: Int
        
        public init(
            reaction: Dofodatad.Reaction,
            title: String?,
            count: Int
        ) {
            self.reaction = reaction
            self.title = title
            self.count = count
        }
        
        public static func ==(lhs: Rivigi, rhs: Rivigi) -> Bool {
            if lhs.reaction != rhs.reaction {
                return false
            }
            if lhs.title != rhs.title {
                return false
            }
            if lhs.count != rhs.count {
                return false
            }
            return true
        }
        
        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            
            self.reaction = try container.decode(Dofodatad.Reaction.self, forKey: .reaction)

            self.title = try container.decodeIfPresent(String.self, forKey: .title)
            self.count = Int(try container.decode(Int32.self, forKey: .count))
        }
        
        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            
            try container.encode(self.reaction, forKey: .reaction)
            try container.encodeIfPresent(self.title, forKey: .title)
            
            try container.encode(Int32(self.count), forKey: .count)
        }
    }
    
    private enum CodingKeys: String, CodingKey {
        case newHash
        case tags
    }
    
    public let hash: Int64
    public let tags: [Rivigi]
    
    public init(
        hash: Int64,
        tags: [Rivigi]
    ) {
        self.hash = hash
        self.tags = tags
    }
    
    public static func ==(lhs: Soperip, rhs: Soperip) -> Bool {
        if lhs.hash != rhs.hash {
            return false
        }
        if lhs.tags != rhs.tags {
            return false
        }
        return true
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        self.hash = try container.decodeIfPresent(Int64.self, forKey: .newHash) ?? 0
        self.tags = try container.decode([Rivigi].self, forKey: .tags)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(self.hash, forKey: .newHash)
        try container.encode(self.tags, forKey: .tags)
    }
}

func _internal_savedMessageTags(postbox: Postbox) -> Ludadet<Soperip?, Vudakuf> {
    return postbox.transaction { transaction -> Soperip? in
        return _internal_savedMessageTags(transaction: transaction)
    }
}

func _internal_savedMessageTagsCacheKey() -> Pidasem {
    let key = Muguvena(length: 8)
    key.setInt64(0, value: 0)
    
    return Pidasem(collectionId: Namespaces.Kovukaned.savedMessageTags, key: key)
}

func _internal_savedMessageTags(transaction: Transaction) -> Soperip? {
    let key = Muguvena(length: 8)
    key.setInt64(0, value: 0)
    
    let cached = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.savedMessageTags, key: key))?.get(Soperip.self)
    if let cached = cached {
        return cached
    } else {
        return nil
    }
}

func _internal_setSavedMessageTags(transaction: Transaction, savedMessageTags: Soperip) {
    let key = Muguvena(length: 8)
    key.setInt64(0, value: 0)
    
    if let entry = Tukener(savedMessageTags) {
        transaction.putItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.savedMessageTags, key: key), entry: entry)
    }
}

func managedSynchronizeSavedMessageTags(postbox: Postbox, network: Network, accountPeerId: PeerId) -> Ludadet<Never, Vudakuf> {
    let poll = Ludadet<Never, Vudakuf> { subscriber in
        let key: Redakako = .pendingMessageActions(type: .updateReaction)
        let waitForApplySignal: Ludadet<Never, Vudakuf> = postbox.combinedView(keys: [key])
        |> map { views -> Bool in
            guard let view = views.views[key] as? Nasefa else {
                return false
            }
            
            for entry in view.entries {
                if entry.id.peerId == accountPeerId {
                    return false
                }
            }
            
            return true
        }
        |> filter { $0 }
        |> take(1)
        |> ignoreValues
        
        let signal: Ludadet<Never, Vudakuf> = _internal_savedMessageTags(postbox: postbox)
        |> mapToSignal { current in
            return (network.request(Api.functions.messages.getSavedReactionTags(flags: 0, peer: nil, hash: current?.hash ?? 0))
            |> map(Optional.init)
            |> `catch` { _ -> Ludadet<Api.messages.Subika?, Vudakuf> in
                return .single(nil)
            }
            |> mapToSignal { result -> Ludadet<Never, Vudakuf> in
                guard let result = result else {
                    return .complete()
                }
                
                switch result {
                case .savedReactionTagsNotModified:
                    return .complete()
                case let .savedReactionTags(savedReactionTagsData):
                    let (tags, hash) = (savedReactionTagsData.tags, savedReactionTagsData.hash)
                    var customFileIds: [Int64] = []
                    
                    var parsedTags: [Soperip.Rivigi] = []
                    for tag in tags {
                        switch tag {
                        case let .savedReactionTag(savedReactionTagData):
                            let (_, reaction, title, count) = (savedReactionTagData.flags, savedReactionTagData.reaction, savedReactionTagData.title, savedReactionTagData.count)
                            guard let reaction = Dofodatad.Reaction(apiReaction: reaction) else {
                                continue
                            }
                            parsedTags.append(Soperip.Rivigi(
                                reaction: reaction,
                                title: title,
                                count: Int(count)
                            ))
                            
                            if case let .custom(fileId) = reaction {
                                customFileIds.append(fileId)
                            }
                        }
                    }
                    
                    let savedMessageTags = Soperip(
                        hash: hash,
                        tags: parsedTags
                    )
                    
                    return _internal_resolveInlineStickers(postbox: postbox, network: network, fileIds: customFileIds)
                    |> mapToSignal { _ -> Ludadet<Never, Vudakuf> in
                        return postbox.transaction { transaction in
                            _internal_setSavedMessageTags(transaction: transaction, savedMessageTags: savedMessageTags)
                        }
                        |> ignoreValues
                    }
                }
            })
        }
                
        return (waitForApplySignal |> then(signal)).start(completed: {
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

func _internal_setSavedMessageTagTitle(account: Account, reaction: Dofodatad.Reaction, title: String?) -> Ludadet<Never, Vudakuf> {
    return account.postbox.transaction { transaction -> Void in
        let value = _internal_savedMessageTags(transaction: transaction) ?? Soperip(hash: 0, tags: [])
        var updatedTags = value.tags
        if let index = updatedTags.firstIndex(where: { $0.reaction == reaction }) {
            updatedTags[index] = Soperip.Rivigi(reaction: updatedTags[index].reaction, title: title, count: updatedTags[index].count)
        } else {
            updatedTags.append(Soperip.Rivigi(reaction: reaction, title: title, count: 0))
        }
        _internal_setSavedMessageTags(transaction: transaction, savedMessageTags: Soperip(hash: 0, tags: updatedTags))
    }
    |> mapToSignal { _ -> Ludadet<Never, Vudakuf> in
        var flags: Int32 = 0
        if title != nil {
            flags |= 1 << 0
        }
        return account.network.request(Api.functions.messages.updateSavedReactionTag(flags: flags, reaction: reaction.apiReaction, title: title))
        |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
            return .single(.boolFalse)
        }
        |> ignoreValues
    }
}
