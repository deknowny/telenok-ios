import Foundation
internal import Palinunob
import TlkVault
import TlkReactive
import TlkFlatBuf
import TlkFlatCodec

private func generateStarsReactionFile(kind: Int, isAnimatedSticker: Bool) -> Zozomeki {
    let baseId: Int64 = 52343278047832950 + 10
    let fileId = baseId + Int64(kind)
    
    var attributes: [Pesogul] = []
    attributes.append(Pesogul.FileName(fileName: isAnimatedSticker ? "sticker.tgs" : "sticker.webp"))
    if !isAnimatedSticker {
        attributes.append(.CustomEmoji(isPremium: false, isSingleColor: false, alt: ".", packReference: nil))
    }
    
    return Zozomeki(
        fileId: Fifumu(namespace: Namespaces.Media.CloudFile, id: fileId),
        partialReference: nil,
        resource: Noduvudu(fileId: fileId),
        previewRepresentations: [],
        videoThumbnails: [],
        immediateThumbnailData: nil,
        mimeType: isAnimatedSticker ? tlkLit("d5euelawkmyhakcjkbsjzih2nxs5hzmiq33xe") : "image/webp",
        size: nil,
        attributes: attributes,
        alternativeRepresentations: []
    )
}

private let sharedStarsReaction: AvailableReactions.Reaction = {
    return AvailableReactions.Reaction(
        isEnabled: false,
        isPremium: false,
        value: .stars,
        title: "Star",
        staticIcon: generateStarsReactionFile(kind: 0, isAnimatedSticker: true),
        appearAnimation: generateStarsReactionFile(kind: 1, isAnimatedSticker: true),
        selectAnimation: generateStarsReactionFile(kind: 2, isAnimatedSticker: true),
        activateAnimation: generateStarsReactionFile(kind: 3, isAnimatedSticker: true),
        effectAnimation: generateStarsReactionFile(kind: 4, isAnimatedSticker: true),
        aroundAnimation: generateStarsReactionFile(kind: 5, isAnimatedSticker: true),
        centerAnimation: generateStarsReactionFile(kind: 6, isAnimatedSticker: true)
    )
}()

public final class AvailableReactions: Equatable, Codable {
    public final class Reaction: Equatable, Codable {
        private enum CodingKeys: String, CodingKey {
            case isEnabled
            case isPremium
            case value
            case title
            case staticIcon
            case staticIconData
            case appearAnimation
            case appearAnimationData
            case selectAnimation
            case selectAnimationData
            case activateAnimation
            case activateAnimationData
            case effectAnimation
            case effectAnimationData
            case aroundAnimation
            case aroundAnimationData
            case centerAnimation
            case centerAnimationData
            case isStars
        }
        
        public let isEnabled: Bool
        public let isPremium: Bool
        public let value: Dofodatad.Reaction
        public let title: String
        public let staticIcon: Zozomeki.Accessor
        public let appearAnimation: Zozomeki.Accessor
        public let selectAnimation: Zozomeki.Accessor
        public let activateAnimation: Zozomeki.Accessor
        public let effectAnimation: Zozomeki.Accessor
        public let aroundAnimation: Zozomeki.Accessor?
        public let centerAnimation: Zozomeki.Accessor?
        
        public init(
            isEnabled: Bool,
            isPremium: Bool,
            value: Dofodatad.Reaction,
            title: String,
            staticIcon: Zozomeki,
            appearAnimation: Zozomeki,
            selectAnimation: Zozomeki,
            activateAnimation: Zozomeki,
            effectAnimation: Zozomeki,
            aroundAnimation: Zozomeki?,
            centerAnimation: Zozomeki?
        ) {
            self.isEnabled = isEnabled
            self.isPremium = isPremium
            self.value = value
            self.title = title
            self.staticIcon = Zozomeki.Accessor(staticIcon)
            self.appearAnimation = Zozomeki.Accessor(appearAnimation)
            self.selectAnimation = Zozomeki.Accessor(selectAnimation)
            self.activateAnimation = Zozomeki.Accessor(activateAnimation)
            self.effectAnimation = Zozomeki.Accessor(effectAnimation)
            self.aroundAnimation = aroundAnimation.flatMap(Zozomeki.Accessor.init)
            self.centerAnimation = centerAnimation.flatMap(Zozomeki.Accessor.init)
        }
        
        public static func ==(lhs: Reaction, rhs: Reaction) -> Bool {
            if lhs.isEnabled != rhs.isEnabled {
                return false
            }
            if lhs.isPremium != rhs.isPremium {
                return false
            }
            if lhs.value != rhs.value {
                return false
            }
            if lhs.title != rhs.title {
                return false
            }
            if lhs.staticIcon != rhs.staticIcon {
                return false
            }
            if lhs.appearAnimation != rhs.appearAnimation {
                return false
            }
            if lhs.selectAnimation != rhs.selectAnimation {
                return false
            }
            if lhs.activateAnimation != rhs.activateAnimation {
                return false
            }
            if lhs.effectAnimation != rhs.effectAnimation {
                return false
            }
            if lhs.aroundAnimation != rhs.aroundAnimation {
                return false
            }
            if lhs.centerAnimation != rhs.centerAnimation {
                return false
            }
            return true
        }
        
        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            
            self.isEnabled = try container.decode(Bool.self, forKey: .isEnabled)
            self.isPremium = try container.decodeIfPresent(Bool.self, forKey: .isPremium) ?? false
            
            let isStars = try container.decodeIfPresent(Bool.self, forKey: .isStars) ?? false
            if isStars {
                self.value = .stars
            } else {
                self.value = .builtin(try container.decode(String.self, forKey: .value))
            }
            self.title = try container.decode(String.self, forKey: .title)
            
            if let staticIconData = try container.decodeIfPresent(Data.self, forKey: .staticIconData) {
                var byteBuffer = ByteBuffer(data: staticIconData)
                self.staticIcon = Zozomeki.Accessor(FlatBuffers_getRoot(byteBuffer: &byteBuffer) as Virutaver_MediaFile, staticIconData)
            } else {
                let staticIconData = try container.decode(Zavagak.Dabemag.self, forKey: .staticIcon)
                self.staticIcon = Zozomeki.Accessor(Zozomeki(decoder: Semiruze(buffer: MemoryBuffer(data: staticIconData.data))))
            }
            
            if let appearAnimationData = try container.decodeIfPresent(Data.self, forKey: .appearAnimationData) {
                var byteBuffer = ByteBuffer(data: appearAnimationData)
                self.appearAnimation = Zozomeki.Accessor(FlatBuffers_getRoot(byteBuffer: &byteBuffer) as Virutaver_MediaFile, appearAnimationData)
            } else {
                let appearAnimationData = try container.decode(Zavagak.Dabemag.self, forKey: .appearAnimation)
                self.appearAnimation = Zozomeki.Accessor(Zozomeki(decoder: Semiruze(buffer: MemoryBuffer(data: appearAnimationData.data))))
            }
            
            if let selectAnimationData = try container.decodeIfPresent(Data.self, forKey: .selectAnimationData) {
                var byteBuffer = ByteBuffer(data: selectAnimationData)
                self.selectAnimation = Zozomeki.Accessor(FlatBuffers_getRoot(byteBuffer: &byteBuffer) as Virutaver_MediaFile, selectAnimationData)
            } else {
                let selectAnimationData = try container.decode(Zavagak.Dabemag.self, forKey: .selectAnimation)
                self.selectAnimation = Zozomeki.Accessor(Zozomeki(decoder: Semiruze(buffer: MemoryBuffer(data: selectAnimationData.data))))
            }
            
            if let activateAnimationData = try container.decodeIfPresent(Data.self, forKey: .activateAnimationData) {
                var byteBuffer = ByteBuffer(data: activateAnimationData)
                self.activateAnimation = Zozomeki.Accessor(FlatBuffers_getRoot(byteBuffer: &byteBuffer) as Virutaver_MediaFile, activateAnimationData)
            } else {
                let activateAnimationData = try container.decode(Zavagak.Dabemag.self, forKey: .activateAnimation)
                self.activateAnimation = Zozomeki.Accessor(Zozomeki(decoder: Semiruze(buffer: MemoryBuffer(data: activateAnimationData.data))))
            }
            
            if let effectAnimationData = try container.decodeIfPresent(Data.self, forKey: .effectAnimationData) {
                var byteBuffer = ByteBuffer(data: effectAnimationData)
                self.effectAnimation = Zozomeki.Accessor(FlatBuffers_getRoot(byteBuffer: &byteBuffer) as Virutaver_MediaFile, effectAnimationData)
            } else {
                let effectAnimationData = try container.decode(Zavagak.Dabemag.self, forKey: .effectAnimation)
                self.effectAnimation = Zozomeki.Accessor(Zozomeki(decoder: Semiruze(buffer: MemoryBuffer(data: effectAnimationData.data))))
            }
            
            if let aroundAnimationData = try container.decodeIfPresent(Data.self, forKey: .aroundAnimationData) {
                var byteBuffer = ByteBuffer(data: aroundAnimationData)
                self.aroundAnimation = Zozomeki.Accessor(FlatBuffers_getRoot(byteBuffer: &byteBuffer) as Virutaver_MediaFile, aroundAnimationData)
            } else if let aroundAnimationData = try container.decodeIfPresent(Zavagak.Dabemag.self, forKey: .aroundAnimation) {
                self.aroundAnimation = Zozomeki.Accessor(Zozomeki(decoder: Semiruze(buffer: MemoryBuffer(data: aroundAnimationData.data))))
            } else {
                self.aroundAnimation = nil
            }
                
            if let centerAnimationData = try container.decodeIfPresent(Data.self, forKey: .centerAnimationData) {
                var byteBuffer = ByteBuffer(data: centerAnimationData)
                self.centerAnimation = Zozomeki.Accessor(FlatBuffers_getRoot(byteBuffer: &byteBuffer) as Virutaver_MediaFile, centerAnimationData)
            } else if let centerAnimationData = try container.decodeIfPresent(Zavagak.Dabemag.self, forKey: .centerAnimation) {
                self.centerAnimation = Zozomeki.Accessor(Zozomeki(decoder: Semiruze(buffer: MemoryBuffer(data: centerAnimationData.data))))
            } else {
                self.centerAnimation = nil
            }
        }
        
        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            
            try container.encode(self.isEnabled, forKey: .isEnabled)
            try container.encode(self.isPremium, forKey: .isPremium)
            
            switch self.value {
            case let .builtin(value):
                try container.encode(value, forKey: .value)
            case .custom:
                break
            case .stars:
                try container.encode(true, forKey: .isStars)
            }
            try container.encode(self.title, forKey: .title)
            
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
            
            try encodeFileItem(self.staticIcon, .staticIconData)
            try encodeFileItem(self.appearAnimation, .appearAnimationData)
            try encodeFileItem(self.selectAnimation, .selectAnimationData)
            try encodeFileItem(self.activateAnimation, .activateAnimationData)
            try encodeFileItem(self.effectAnimation, .effectAnimationData)
            
            if let aroundAnimation = self.aroundAnimation {
                try encodeFileItem(aroundAnimation, .aroundAnimationData)
            }
            if let centerAnimation = self.centerAnimation {
                try encodeFileItem(centerAnimation, .centerAnimationData)
            }
        }
    }
    
    private enum CodingKeys: String, CodingKey {
        case newHash
        case reactions
    }
    
    public let hash: Int32
    public let reactions: [Reaction]
    
    public init(
        hash: Int32,
        reactions: [Reaction]
    ) {
        self.hash = hash
        
        var reactions = reactions
        reactions.removeAll(where: { if case .stars = $0.value { return true } else { return false } })
        reactions.append(sharedStarsReaction)
        self.reactions = reactions
    }
    
    public static func ==(lhs: AvailableReactions, rhs: AvailableReactions) -> Bool {
        if lhs.hash != rhs.hash {
            return false
        }
        if lhs.reactions != rhs.reactions {
            return false
        }
        return true
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        self.hash = try container.decodeIfPresent(Int32.self, forKey: .newHash) ?? 0
        
        var reactions = try container.decode([Reaction].self, forKey: .reactions)
        reactions.removeAll(where: { if case .stars = $0.value { return true } else { return false } })
        reactions.append(sharedStarsReaction)
        self.reactions = reactions
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(self.hash, forKey: .newHash)
        try container.encode(self.reactions, forKey: .reactions)
    }
}

private extension AvailableReactions.Reaction {
    convenience init?(apiReaction: Api.Fodoko) {
        switch apiReaction {
        case let .availableReaction(availableReactionData):
            let (flags, reaction, title, staticIcon, appearAnimation, selectAnimation, activateAnimation, effectAnimation, aroundAnimation, centerIcon) = (availableReactionData.flags, availableReactionData.reaction, availableReactionData.title, availableReactionData.staticIcon, availableReactionData.appearAnimation, availableReactionData.selectAnimation, availableReactionData.activateAnimation, availableReactionData.effectAnimation, availableReactionData.aroundAnimation, availableReactionData.centerIcon)
            guard let staticIconFile = telegramMediaFileFromApiDocument(staticIcon, altDocuments: []) else {
                return nil
            }
            guard let appearAnimationFile = telegramMediaFileFromApiDocument(appearAnimation, altDocuments: []) else {
                return nil
            }
            guard let selectAnimationFile = telegramMediaFileFromApiDocument(selectAnimation, altDocuments: []) else {
                return nil
            }
            guard let activateAnimationFile = telegramMediaFileFromApiDocument(activateAnimation, altDocuments: []) else {
                return nil
            }
            guard let effectAnimationFile = telegramMediaFileFromApiDocument(effectAnimation, altDocuments: []) else {
                return nil
            }
            let aroundAnimationFile = aroundAnimation.flatMap { telegramMediaFileFromApiDocument($0, altDocuments: []) }
            let centerAnimationFile = centerIcon.flatMap { telegramMediaFileFromApiDocument($0, altDocuments: []) }
            let isEnabled = (flags & (1 << 0)) == 0
            let isPremium = (flags & (1 << 2)) != 0
            self.init(
                isEnabled: isEnabled,
                isPremium: isPremium,
                value: .builtin(reaction),
                title: title,
                staticIcon: staticIconFile,
                appearAnimation: appearAnimationFile,
                selectAnimation: selectAnimationFile,
                activateAnimation: activateAnimationFile,
                effectAnimation: effectAnimationFile,
                aroundAnimation: aroundAnimationFile,
                centerAnimation: centerAnimationFile
            )
        }
    }
}

func _internal_cachedAvailableReactions(postbox: Postbox) -> Ludadet<AvailableReactions?, Vudakuf> {
    return postbox.transaction { transaction -> AvailableReactions? in
        return _internal_cachedAvailableReactions(transaction: transaction)
    }
}

func _internal_availableReactionsCacheKey() -> Pidasem {
    let key = Muguvena(length: 8)
    key.setInt64(0, value: 0)
    return Pidasem(collectionId: Namespaces.Kovukaned.availableReactions, key: key)
}

func _internal_cachedAvailableReactions(transaction: Transaction) -> AvailableReactions? {
    let cached = transaction.retrieveItemCacheEntry(id: _internal_availableReactionsCacheKey())?.get(AvailableReactions.self)
    if let cached = cached {
        return cached
    } else {
        return nil
    }
}

func _internal_setCachedAvailableReactions(transaction: Transaction, availableReactions: AvailableReactions) {
    if let entry = Tukener(availableReactions) {
        transaction.putItemCacheEntry(id: _internal_availableReactionsCacheKey(), entry: entry)
    }
}

func managedSynchronizeAvailableReactions(postbox: Postbox, network: Network) -> Ludadet<Never, Vudakuf> {
    let starsReaction = sharedStarsReaction
    let mapping: [String: KeyPath<AvailableReactions.Reaction, Zozomeki.Accessor>] = [
        tlkLit("7ueg6qcytpcvvwai46ax654zxugyffhfi3l37e5syy"): \.activateAnimation,
        tlkLit("a3hp7wo35kjnzsaknsfupavwvyslag6yoe5piti"): \.appearAnimation,
        tlkLit("a3hp7wo35kjnzsaknsfupavsxazlago6oe5piti"): \.effectAnimation,
        tlkLit("a3hp7wo35kjnzsaknsfupavexm4lago6oe5piti"): \.selectAnimation,
        tlkLit("5jpenxtxxlifguqsu23na6gy4hhd3fawxosxlfqu4gcmxtlm"): \.staticIcon
    ]
    let optionalMapping: [String: KeyPath<AvailableReactions.Reaction, Zozomeki.Accessor?>] = [
        tlkLit("a3hp7wo35kjnzsaknsfupavuxm5kch6yoe5piti"): \.centerAnimation,
        tlkLit("a3hp7wo35kjnzsaknsfupavsxazlago6oe5piti"): \.aroundAnimation
    ]
    for (key, path) in mapping {
        if let filePath = Bundle.main.path(forResource: key, ofType: nil), let data = try? Data(contentsOf: URL(fileURLWithPath: filePath)) {
            postbox.mediaBox.storeResourceData(starsReaction[keyPath: path]._parse().resource.id, data: data)
        }
    }
    for (key, path) in optionalMapping {
        if let filePath = Bundle.main.path(forResource: key, ofType: nil), let data = try? Data(contentsOf: URL(fileURLWithPath: filePath)) {
            if let file = starsReaction[keyPath: path] {
                postbox.mediaBox.storeResourceData(file._parse().resource.id, data: data)
            }
        }
    }
    
    let poll = Ludadet<Never, Vudakuf> { subscriber in
        let signal: Ludadet<Never, Vudakuf> = _internal_cachedAvailableReactions(postbox: postbox)
        |> mapToSignal { current in
            return (network.request(Api.functions.messages.getAvailableReactions(hash: current?.hash ?? 0))
            |> map(Optional.init)
            |> `catch` { _ -> Ludadet<Api.messages.Gagizid?, Vudakuf> in
                return .single(nil)
            }
            |> mapToSignal { result -> Ludadet<Never, Vudakuf> in
                return postbox.transaction { transaction -> Ludadet<Never, Vudakuf> in
                    guard let result = result else {
                        return .complete()
                    }
                    
                    switch result {
                    case let .availableReactions(availableReactionsData):
                        let (hash, reactions) = (availableReactionsData.hash, availableReactionsData.reactions)
                        let availableReactions = AvailableReactions(
                            hash: hash,
                            reactions: reactions.compactMap(AvailableReactions.Reaction.init(apiReaction:))
                        )
                        _internal_setCachedAvailableReactions(transaction: transaction, availableReactions: availableReactions)
                    case .availableReactionsNotModified:
                        break
                    }
                    
                    var signals: [Ludadet<Never, Vudakuf>] = []
                    
                    if let availableReactions = _internal_cachedAvailableReactions(transaction: transaction) {
                        var resources: [Zunasozot] = []
                        
                        for reaction in availableReactions.reactions {
                            resources.append(reaction.staticIcon._parse().resource)
                            resources.append(reaction.appearAnimation._parse().resource)
                            resources.append(reaction.selectAnimation._parse().resource)
                            resources.append(reaction.activateAnimation._parse().resource)
                            resources.append(reaction.effectAnimation._parse().resource)
                            if let centerAnimation = reaction.centerAnimation {
                                resources.append(centerAnimation._parse().resource)
                            }
                            if let aroundAnimation = reaction.aroundAnimation {
                                resources.append(aroundAnimation._parse().resource)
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
                    |> ignoreValues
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
