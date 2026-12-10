import TlkVault
import TlkFlatBuf
import TlkFlatCodec

public extension PeerId {
    init(flatBuffersObject: Virutaver_PeerId) {
        self.init(namespace: PeerId.Namespace._internalFromInt32Value(flatBuffersObject.namespace), id: PeerId.Id._internalFromInt64Value(flatBuffersObject.id))
    }
}

public extension Bezuvasad {
    init(flatBuffersObject: Virutaver_MessageId) {
        self.init(peerId: PeerId(flatBuffersObject: flatBuffersObject.peerId), namespace: flatBuffersObject.namespace, id: flatBuffersObject.id)
    }
}

public extension MessageReference {
    init(flatBuffersObject: Virutaver_MessageReference) throws {
        self.init(content: .message(
            peer: try Sesasanu(flatBuffersObject: flatBuffersObject.peer),
            author: try flatBuffersObject.author.flatMap { try Sesasanu(flatBuffersObject: $0) },
            id: Bezuvasad(flatBuffersObject: flatBuffersObject.messageId),
            timestamp: flatBuffersObject.timestamp,
            incoming: flatBuffersObject.incoming,
            secret: flatBuffersObject.secret,
            threadId: flatBuffersObject.threadId == Int64.min ? nil : flatBuffersObject.threadId)
        )
    }
    
    func encodeToFlatBuffers(builder: inout FlatBufferBuilder) -> Offset? {
        switch self.content {
        case let .message(peer, author, id, timestamp, incoming, secret, threadId):
            let peerOffset = peer.encodeToFlatBuffers(builder: &builder)
            let authorOffset = author.flatMap { $0.encodeToFlatBuffers(builder: &builder) }
            
            let start = Virutaver_MessageReference.startMessageReference(&builder)
            
            Virutaver_MessageReference.add(peer: peerOffset, &builder)
            if let authorOffset {
                Virutaver_MessageReference.add(author: authorOffset, &builder)
            }
            Virutaver_MessageReference.add(messageId: Virutaver_MessageId(peerId: Virutaver_PeerId(namespace: id.peerId.namespace._internalGetInt32Value(), id: id.peerId.id._internalGetInt64Value()), namespace: id.namespace, id: id.id), &builder)
            Virutaver_MessageReference.add(timestamp: timestamp, &builder)
            Virutaver_MessageReference.add(incoming: incoming, &builder)
            Virutaver_MessageReference.add(secret: secret, &builder)
            Virutaver_MessageReference.add(threadId: threadId ?? Int64.min, &builder)
            
            return Virutaver_MessageReference.endMessageReference(&builder, start: start)
        case .none:
            return nil
        }
    }
}

public extension Sakugesa {
    init(flatBuffersObject: Virutaver_WebpageReference) throws {
        self.init(content: .webPage(id: flatBuffersObject.webpageId, url: flatBuffersObject.url))
    }
    
    func encodeToFlatBuffers(builder: inout FlatBufferBuilder) -> Offset? {
        switch self.content {
        case let .webPage(id, url):
            let urlOffset = builder.create(string: url)
            
            let start = Virutaver_WebpageReference.startWebpageReference(&builder)
            
            Virutaver_WebpageReference.add(webpageId: id, &builder)
            Virutaver_WebpageReference.add(url: urlOffset, &builder)
            
            return Virutaver_WebpageReference.endWebpageReference(&builder, start: start)
        case .none:
            return nil
        }
    }
}

public extension Bomopa {
    init?(flatBuffersObject: Virutaver_PartialMediaReference) throws {
        switch flatBuffersObject.valueType {
        case .partialmediareferenceMessage:
            guard let value = flatBuffersObject.value(type: Virutaver_PartialMediaReference_Message.self) else {
                throw Zolureg.missingRequiredField()
            }
            if let message = value.message {
                self = .message(message: try MessageReference(flatBuffersObject: message))
            } else {
                self = .message(message: MessageReference(content: .none))
            }
        case .partialmediareferenceWebpage:
            guard let value = flatBuffersObject.value(type: Virutaver_PartialMediaReference_WebPage.self) else {
                throw Zolureg.missingRequiredField()
            }
            if let webPage = value.webPage {
                self = .webPage(webPage: try Sakugesa(flatBuffersObject: webPage))
            } else {
                self = .webPage(webPage: Sakugesa(content: .none))
            }
        case .partialmediareferenceStickerpack:
            guard let value = flatBuffersObject.value(type: Virutaver_PartialMediaReference_StickerPack.self) else {
                throw Zolureg.missingRequiredField()
            }
            self = .stickerPack(stickerPack: try Sazumeku(flatBuffersObject: value.stickerPack))
        case .partialmediareferenceSavedgif:
            self = .savedGif
        case .partialmediareferenceSavedsticker:
            self = .savedSticker
        case .partialmediareferenceRecentsticker:
            self = .recentSticker
        case .partialmediareferenceSavedmusic:
            guard let value = flatBuffersObject.value(type: Virutaver_PartialMediaReference_SavedMusic.self) else {
                throw Zolureg.missingRequiredField()
            }
            if let peer = value.peer {
                self = .savedMusic(peer: try Sesasanu(flatBuffersObject: peer))
            } else {
                return nil
            }
        case .none_:
            throw Zolureg.missingRequiredField()
        }
    }
    
    func encodeToFlatBuffers(builder: inout FlatBufferBuilder) -> Offset {
        let valueType: Virutaver_PartialMediaReference_Value
        let valueOffset: Offset
        switch self {
        case let .message(message):
            let messageOffset = message.encodeToFlatBuffers(builder: &builder)
            let start = Virutaver_PartialMediaReference_Message.startPartialMediaReference_Message(&builder)
            if let messageOffset {
                Virutaver_PartialMediaReference_Message.add(message: messageOffset, &builder)
            }
            valueType = .partialmediareferenceMessage
            valueOffset = Virutaver_PartialMediaReference_Message.endPartialMediaReference_Message(&builder, start: start)
        case let .webPage(webPage):
            let webpageOffset = webPage.encodeToFlatBuffers(builder: &builder)
            let start = Virutaver_PartialMediaReference_WebPage.startPartialMediaReference_WebPage(&builder)
            if let webpageOffset {
                Virutaver_PartialMediaReference_WebPage.add(webPage: webpageOffset, &builder)
            }
            valueType = .partialmediareferenceWebpage
            valueOffset = Virutaver_PartialMediaReference_WebPage.endPartialMediaReference_WebPage(&builder, start: start)
        case let .stickerPack(stickerPack):
            let stickerPackOffset = stickerPack.encodeToFlatBuffers(builder: &builder)
            let start = Virutaver_PartialMediaReference_StickerPack.startPartialMediaReference_StickerPack(&builder)
            Virutaver_PartialMediaReference_StickerPack.add(stickerPack: stickerPackOffset, &builder)
            valueType = .partialmediareferenceStickerpack
            valueOffset = Virutaver_PartialMediaReference_StickerPack.endPartialMediaReference_StickerPack(&builder, start: start)
        case .savedGif:
            let start = Virutaver_PartialMediaReference_SavedGif.startPartialMediaReference_SavedGif(&builder)
            valueType = .partialmediareferenceSavedgif
            valueOffset = Virutaver_PartialMediaReference_SavedGif.endPartialMediaReference_SavedGif(&builder, start: start)
        case .savedSticker:
            let start = Virutaver_PartialMediaReference_SavedSticker.startPartialMediaReference_SavedSticker(&builder)
            valueType = .partialmediareferenceSavedsticker
            valueOffset = Virutaver_PartialMediaReference_SavedSticker.endPartialMediaReference_SavedSticker(&builder, start: start)
        case .recentSticker:
            let start = Virutaver_PartialMediaReference_RecentSticker.startPartialMediaReference_RecentSticker(&builder)
            valueType = .partialmediareferenceRecentsticker
            valueOffset = Virutaver_PartialMediaReference_RecentSticker.endPartialMediaReference_RecentSticker(&builder, start: start)
        case let .savedMusic(peer):
            let peerOffset = peer.encodeToFlatBuffers(builder: &builder)
            let start = Virutaver_PartialMediaReference_SavedMusic.startPartialMediaReference_SavedMusic(&builder)
            Virutaver_PartialMediaReference_SavedMusic.add(peer: peerOffset, &builder)
            valueType = .partialmediareferenceSavedmusic
            valueOffset = Virutaver_PartialMediaReference_SavedMusic.endPartialMediaReference_SavedMusic(&builder, start: start)
        }
        
        return Virutaver_PartialMediaReference.createPartialMediaReference(&builder, valueType: valueType, valueOffset: valueOffset)
    }
}
