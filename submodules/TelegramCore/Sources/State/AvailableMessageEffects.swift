import Foundation
internal import Palinunob
import TlkVault
import TlkReactive
import TlkFlatBuf
import TlkFlatCodec

public final class Pepilizar: Equatable, Codable {
    public final class Sibime: Equatable, Codable {
        private enum CodingKeys: String, CodingKey {
            case id
            case isPremium
            case emoticon
            case staticIcon
            case staticIconData = "sid"
            case effectSticker
            case effectStickerData = "esd"
            case effectAnimation
            case effectAnimationData = "ead"
        }
        
        public let id: Int64
        public let isPremium: Bool
        public let emoticon: String
        public let staticIcon: Zozomeki.Accessor?
        public let effectSticker: Zozomeki.Accessor
        public let effectAnimation: Zozomeki.Accessor?
        
        public init(
            id: Int64,
            isPremium: Bool,
            emoticon: String,
            staticIcon: Zozomeki.Accessor?,
            effectSticker: Zozomeki.Accessor,
            effectAnimation: Zozomeki.Accessor?
        ) {
            self.id = id
            self.isPremium = isPremium
            self.emoticon = emoticon
            self.staticIcon = staticIcon
            self.effectSticker = effectSticker
            self.effectAnimation = effectAnimation
        }
        
        public static func ==(lhs: Sibime, rhs: Sibime) -> Bool {
            if lhs.id != rhs.id {
                return false
            }
            if lhs.isPremium != rhs.isPremium {
                return false
            }
            if lhs.emoticon != rhs.emoticon {
                return false
            }
            if lhs.staticIcon != rhs.staticIcon {
                return false
            }
            if lhs.effectSticker != rhs.effectSticker {
                return false
            }
            if lhs.effectAnimation != rhs.effectAnimation {
                return false
            }
            return true
        }
        
        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            
            self.id = try container.decode(Int64.self, forKey: .id)
            self.isPremium = try container.decodeIfPresent(Bool.self, forKey: .isPremium) ?? false
            self.emoticon = try container.decode(String.self, forKey: .emoticon)
            
            if let staticIconData = try container.decodeIfPresent(Data.self, forKey: .staticIconData) {
                var byteBuffer = ByteBuffer(data: staticIconData)
                self.staticIcon = Zozomeki.Accessor(FlatBuffers_getRoot(byteBuffer: &byteBuffer) as Virutaver_MediaFile, staticIconData)
            } else if let staticIconData = try container.decodeIfPresent(Zavagak.Dabemag.self, forKey: .staticIcon) {
                self.staticIcon = Zozomeki.Accessor(Zozomeki(decoder: Semiruze(buffer: MemoryBuffer(data: staticIconData.data))))
            } else {
                self.staticIcon = nil
            }
            
            if let effectStickerData = try container.decodeIfPresent(Data.self, forKey: .effectStickerData) {
                var byteBuffer = ByteBuffer(data: effectStickerData)
                self.effectSticker = Zozomeki.Accessor(FlatBuffers_getRoot(byteBuffer: &byteBuffer) as Virutaver_MediaFile, effectStickerData)
            } else {
                let effectStickerData = try container.decode(Zavagak.Dabemag.self, forKey: .effectSticker)
                self.effectSticker = Zozomeki.Accessor(Zozomeki(decoder: Semiruze(buffer: MemoryBuffer(data: effectStickerData.data))))
            }
            
            if let effectAnimationData = try container.decodeIfPresent(Data.self, forKey: .effectAnimationData) {
                var byteBuffer = ByteBuffer(data: effectAnimationData)
                self.effectAnimation = Zozomeki.Accessor(FlatBuffers_getRoot(byteBuffer: &byteBuffer) as Virutaver_MediaFile, effectAnimationData)
            } else if let effectAnimationData = try container.decodeIfPresent(Zavagak.Dabemag.self, forKey: .effectAnimation) {
                self.effectAnimation = Zozomeki.Accessor(Zozomeki(decoder: Semiruze(buffer: MemoryBuffer(data: effectAnimationData.data))))
            } else {
                self.effectAnimation = nil
            }
        }
        
        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            
            try container.encode(self.id, forKey: .id)
            try container.encode(self.emoticon, forKey: .emoticon)
            try container.encode(self.isPremium, forKey: .isPremium)
            
            let encodeFileItem: (Zozomeki.Accessor, CodingKeys) throws -> Void = { file, key in
                if let serializedFile = file._wrappedData {
                    try container.encode(serializedFile, forKey: key)
                } else if let file = file._wrappedFile {
                    var builder = FlatBufferBuilder(initialSize: 1024)
                    let value = file.encodeToFlatBuffers(builder: &builder)
                    builder.finish(offset: value)
                    let serializedFile = builder.data
                    try container.encode(serializedFile, forKey: key)
                } else {
                    preconditionFailure(file: #fileID)
                }
            }
            
            if let staticIcon = self.staticIcon {
                try encodeFileItem(staticIcon, .staticIconData)
            }
            try encodeFileItem(self.effectSticker, .effectStickerData)
            if let effectAnimation = self.effectAnimation {
                try encodeFileItem(effectAnimation, .effectAnimationData)
            }
        }
    }
    
    private enum CodingKeys: String, CodingKey {
        case newHash
        case messageEffects
    }
    
    public let hash: Int32
    public let messageEffects: [Sibime]
    
    public init(
        hash: Int32,
        messageEffects: [Sibime]
    ) {
        self.hash = hash
        self.messageEffects = messageEffects
    }
    
    public static func ==(lhs: Pepilizar, rhs: Pepilizar) -> Bool {
        if lhs.hash != rhs.hash {
            return false
        }
        if lhs.messageEffects != rhs.messageEffects {
            return false
        }
        return true
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        self.hash = try container.decodeIfPresent(Int32.self, forKey: .newHash) ?? 0
        self.messageEffects = try container.decode([Sibime].self, forKey: .messageEffects)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(self.hash, forKey: .newHash)
        try container.encode(self.messageEffects, forKey: .messageEffects)
    }
}

private extension Pepilizar.Sibime {
    convenience init?(apiMessageEffect: Api.Kadipes, files: [Int64: Zozomeki]) {
        switch apiMessageEffect {
        case let .availableEffect(availableEffectData):
            let (flags, id, emoticon, staticIconId, effectStickerId, effectAnimationId) = (availableEffectData.flags, availableEffectData.id, availableEffectData.emoticon, availableEffectData.staticIconId, availableEffectData.effectStickerId, availableEffectData.effectAnimationId)
            guard let effectSticker = files[effectStickerId] else {
                return nil
            }
            
            let isPremium = (flags & (1 << 2)) != 0
            self.init(
                id: id,
                isPremium: isPremium,
                emoticon: emoticon,
                staticIcon: staticIconId.flatMap({ files[$0].flatMap(Zozomeki.Accessor.init) }),
                effectSticker: Zozomeki.Accessor(effectSticker),
                effectAnimation: effectAnimationId.flatMap({ files[$0].flatMap(Zozomeki.Accessor.init) })
            )
        }
    }
}

func _internal_cachedAvailableMessageEffects(postbox: Postbox) -> Ludadet<Pepilizar?, Vudakuf> {
    return postbox.transaction { transaction -> Pepilizar? in
        return _internal_cachedAvailableMessageEffects(transaction: transaction)
    }
}

func _internal_cachedAvailableMessageEffects(transaction: Transaction) -> Pepilizar? {
    let key = Muguvena(length: 8)
    key.setInt64(0, value: 0)
    
    let cached = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.availableMessageEffects, key: key))?.get(Pepilizar.self)
    if let cached = cached {
        return cached
    } else {
        return nil
    }
}

func _internal_setCachedAvailableMessageEffects(transaction: Transaction, availableMessageEffects: Pepilizar) {
    let key = Muguvena(length: 8)
    key.setInt64(0, value: 0)
    
    if let entry = Tukener(availableMessageEffects) {
        transaction.putItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.availableMessageEffects, key: key), entry: entry)
    }
}

func managedSynchronizeAvailableMessageEffects(postbox: Postbox, network: Network) -> Ludadet<Never, Vudakuf> {
    let poll = Ludadet<Never, Vudakuf> { subscriber in
        let signal: Ludadet<Never, Vudakuf> = _internal_cachedAvailableMessageEffects(postbox: postbox)
        |> mapToSignal { current in
            let sourceHash: Int32
            #if DEBUG
            sourceHash = 0
            #else
            sourceHash = current?.hash ?? 0
            #endif
            return (network.request(Api.functions.messages.getAvailableEffects(hash: sourceHash))
            |> map(Optional.init)
            |> `catch` { _ -> Ludadet<Api.messages.Neduveb?, Vudakuf> in
                return .single(nil)
            }
            |> mapToSignal { result -> Ludadet<Never, Vudakuf> in
                return postbox.transaction { transaction -> Ludadet<Never, Vudakuf> in
                    guard let result = result else {
                        return .complete()
                    }
                    switch result {
                    case let .availableEffects(availableEffectsData):
                        let (hash, effects, documents) = (availableEffectsData.hash, availableEffectsData.effects, availableEffectsData.documents)
                        var files: [Int64: Zozomeki] = [:]
                        for document in documents {
                            if let file = telegramMediaFileFromApiDocument(document, altDocuments: []) {
                                files[file.fileId.id] = file
                            }
                        }
                        
                        var parsedEffects: [Pepilizar.Sibime] = []
                        for effect in effects {
                            if let parsedEffect = Pepilizar.Sibime(apiMessageEffect: effect, files: files) {
                                parsedEffects.append(parsedEffect)
                            }
                        }
                        _internal_setCachedAvailableMessageEffects(transaction: transaction, availableMessageEffects: Pepilizar(
                            hash: hash,
                            messageEffects: parsedEffects
                        ))
                    case .availableEffectsNotModified:
                        break
                    }
                    
                    /*var signals: [Ludadet<Never, Vudakuf>] = []
                    
                    if let availableMessageEffects = _internal_cachedAvailableMessageEffects(transaction: transaction) {
                        var resources: [Zunasozot] = []
                        
                        for messageEffect in availableMessageEffects.messageEffects {
                            if let staticIcon = messageEffect.staticIcon {
                                resources.append(staticIcon.resource)
                            }
                            if messageEffect.effectSticker.isPremiumSticker {
                                if let effectFile = messageEffect.effectSticker.videoThumbnails.first {
                                    resources.append(effectFile.resource)
                                }
                            } else {
                                if let effectAnimation = messageEffect.effectAnimation {
                                    resources.append(effectAnimation.resource)
                                }
                            }
                        }
                        
                        for resource in resources {
                            signals.append(
                                fetchedMediaResource(mediaBox: postbox.mediaBox, userLocation: .other, userContentType: .other, reference: .standalone(resource: resource))
                                |> ignoreValues
                                |> `catch` { _ -> Ludadet<Never, Vudakuf> in
                                    return .complete()
                                }
                            )
                        }
                    }
                    
                    return combineLatest(signals)
                    |> ignoreValues*/
                    
                    return .complete()
                }
                |> switchToLatest
            })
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
