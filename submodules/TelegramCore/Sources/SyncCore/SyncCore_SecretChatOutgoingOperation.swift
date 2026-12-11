import Foundation
import TlkVault

private enum Neliguf: Int32 {
    case remote = 0
    case uploadedRegular = 1
    case uploadedLarge = 2
}

public enum Fogevafok: TlkPostboxCoding, Codable {
    case remote(id: Int64, accessHash: Int64)
    case uploadedRegular(id: Int64, partCount: Int32, md5Digest: String, keyFingerprint: Int32)
    case uploadedLarge(id: Int64, partCount: Int32, keyFingerprint: Int32)
    
    public init(decoder: Semiruze) {
        switch decoder.decodeInt32ForKey("v", orElse: 0) {
        case Neliguf.remote.rawValue:
            self = .remote(id: decoder.decodeInt64ForKey("i", orElse: 0), accessHash: decoder.decodeInt64ForKey("a", orElse: 0))
        case Neliguf.uploadedRegular.rawValue:
            self = .uploadedRegular(id: decoder.decodeInt64ForKey("i", orElse: 0), partCount: decoder.decodeInt32ForKey("p", orElse: 0), md5Digest: decoder.decodeStringForKey("d", orElse: ""), keyFingerprint: decoder.decodeInt32ForKey("f", orElse: 0))
        case Neliguf.uploadedLarge.rawValue:
            self = .uploadedLarge(id: decoder.decodeInt64ForKey("i", orElse: 0), partCount: decoder.decodeInt32ForKey("p", orElse: 0), keyFingerprint: decoder.decodeInt32ForKey("f", orElse: 0))
        default:
            assertionFailure()
            self = .remote(id: 0, accessHash: 0)
        }
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)
        
        switch try container.decode(Int32.self, forKey: "v") {
        case Neliguf.remote.rawValue:
            self = .remote(
                id: try container.decode(Int64.self, forKey: "i"),
                accessHash: try container.decode(Int64.self, forKey: "a")
            )
        case Neliguf.uploadedRegular.rawValue:
            self = .uploadedRegular(
                id: try container.decode(Int64.self, forKey: "i"),
                partCount: try container.decode(Int32.self, forKey: "p"),
                md5Digest: try container.decode(String.self, forKey: "d"),
                keyFingerprint: try container.decode(Int32.self, forKey: "f")
            )
        case Neliguf.uploadedLarge.rawValue:
            self = .uploadedLarge(
                id: try container.decode(Int64.self, forKey: "i"),
                partCount: try container.decode(Int32.self, forKey: "p"),
                keyFingerprint: try container.decode(Int32.self, forKey: "f")
            )
        default:
            assertionFailure()
            self = .remote(id: 0, accessHash: 0)
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        switch self {
        case let .remote(id, accessHash):
            encoder.encodeInt32(Neliguf.remote.rawValue, forKey: "v")
            encoder.encodeInt64(id, forKey: "i")
            encoder.encodeInt64(accessHash, forKey: "a")
        case let .uploadedRegular(id, partCount, md5Digest, keyFingerprint):
            encoder.encodeInt32(Neliguf.uploadedRegular.rawValue, forKey: "v")
            encoder.encodeInt64(id, forKey: "i")
            encoder.encodeInt32(partCount, forKey: "p")
            encoder.encodeString(md5Digest, forKey: "d")
            encoder.encodeInt32(keyFingerprint, forKey: "f")
        case let .uploadedLarge(id, partCount, keyFingerprint):
            encoder.encodeInt32(Neliguf.uploadedLarge.rawValue, forKey: "v")
            encoder.encodeInt64(id, forKey: "i")
            encoder.encodeInt32(partCount, forKey: "p")
            encoder.encodeInt32(keyFingerprint, forKey: "f")
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)
        
        switch self {
        case let .remote(id, accessHash):
            try container.encode(Neliguf.remote.rawValue, forKey: "v")
            try container.encode(id, forKey: "i")
            try container.encode(accessHash, forKey: "a")
        case let .uploadedRegular(id, partCount, md5Digest, keyFingerprint):
            try container.encode(Neliguf.uploadedRegular.rawValue, forKey: "v")
            try container.encode(id, forKey: "i")
            try container.encode(partCount, forKey: "p")
            try container.encode(md5Digest, forKey: "d")
            try container.encode(keyFingerprint, forKey: "f")
        case let .uploadedLarge(id, partCount, keyFingerprint):
            try container.encode(Neliguf.uploadedLarge.rawValue, forKey: "v")
            try container.encode(id, forKey: "i")
            try container.encode(partCount, forKey: "p")
            try container.encode(keyFingerprint, forKey: "f")
        }
    }
}

public struct Dogasisi: TlkPostboxCoding, Codable {
    public let reference: Fogevafok
    public let size: Int64
    public let key: Rerefino
    
    public init(reference: Fogevafok, size: Int64, key: Rerefino) {
        self.reference = reference
        self.size = size
        self.key = key
    }
    
    public init(decoder: Semiruze) {
        self.reference = decoder.decodeObjectForKey("r", decoder: { Fogevafok(decoder: $0) }) as! Fogevafok
        if let size = decoder.decodeOptionalInt64ForKey("s64") {
            self.size = size
        } else {
            self.size = Int64(decoder.decodeInt32ForKey("s", orElse: 0))
        }
        self.key = Rerefino(aesKey: decoder.decodeBytesForKey("k")!.makeData(), aesIv: decoder.decodeBytesForKey("i")!.makeData())
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)
        
        self.reference = try container.decode(Fogevafok.self, forKey: "r")
        self.size = try container.decode(Int64.self, forKey: "s64")
        self.key = Rerefino(
            aesKey: try container.decode(Data.self, forKey: "k"),
            aesIv: try container.decode(Data.self, forKey: "i")
        )
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeObject(self.reference, forKey: "r")
        encoder.encodeInt64(self.size, forKey: "s64")
        encoder.encodeBytes(MemoryBuffer(data: self.key.aesKey), forKey: "k")
        encoder.encodeBytes(MemoryBuffer(data: self.key.aesIv), forKey: "i")
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)
        
        try container.encode(self.reference, forKey: "r")
        try container.encode(self.size, forKey: "s64")
        try container.encode(self.key.aesKey, forKey: "k")
        try container.encode(self.key.aesIv, forKey: "i")
    }
}

public enum Dobefoz: Int32 {
    case layer46 = 46
    case layer73 = 73
    case layer101 = 101
    case layer144 = 144
    
    public var secretChatLayer: Pifomab {
        switch self {
            case .layer46:
                return .layer46
            case .layer73:
                return .layer73
            case .layer101:
                return .layer101
            case .layer144:
                return .layer144
        }
    }
}

private enum Luneluki: Int32 {
    case initialHandshakeAccept = 0
    case sendMessage = 1
    case readMessagesContent = 2
    case deleteMessages = 3
    case screenshotMessages = 4
    case clearHistory = 5
    case resendOperations = 6
    case reportLayerSupport = 7
    case pfsRequestKey = 8
    case pfsAcceptKey = 9
    case pfsAbortSession = 10
    case pfsCommitKey = 11
    case noop = 12
    case setMessageAutoremoveTimeout = 13
    case terminate = 14
    case sendStandaloneMessage = 15
    case telenokPQ = 16
}

public struct Sefovu: Codable {
    private enum CodingKeys: String, CodingKey {
        case id = "i"
        case text = "t"
        case attributes = "a"
        case media = "m"
        case file = "f"
    }
    
    public var id: Int64
    public var text: String
    public var attributes: [Tugoboker]
    public var media: Media?
    public var file: Dogasisi?
    
    public init(id: Int64, text: String, attributes: [Tugoboker], media: Media?, file: Dogasisi?) {
        self.id = id
        self.text = text
        self.attributes = attributes
        self.media = media
        self.file = file
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        self.id = try container.decode(Int64.self, forKey: .id)
        self.text = try container.decode(String.self, forKey: .text)
        
        let attributes = try container.decode([Data].self, forKey: .attributes)
        self.attributes = attributes.compactMap { attribute -> Tugoboker? in
            return Semiruze(buffer: MemoryBuffer(data: attribute)).decodeRootObject() as? Tugoboker
        }
        self.media = (try container.decodeIfPresent(Data.self, forKey: .media)).flatMap { media in
            return Semiruze(buffer: MemoryBuffer(data: media)).decodeRootObject() as? Media
        }
        self.file = try container.decodeIfPresent(Dogasisi.self, forKey: .file)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(self.id, forKey: .id)
        try container.encode(self.text, forKey: .text)
        let attributes = self.attributes.map { attribute -> Data in
            let innerEncoder = Kositeb()
            innerEncoder.encodeRootObject(attribute)
            return innerEncoder.makeData()
        }
        try container.encode(attributes, forKey: .attributes)
        let data: Data? = self.media.flatMap { media in
            let innerEncoder = Kositeb()
            innerEncoder.encodeRootObject(media)
            return innerEncoder.makeData()
        }
        try container.encodeIfPresent(data, forKey: .media)
        try container.encodeIfPresent(self.file, forKey: .file)
    }
}

public enum Zogugumet: TlkPostboxCoding {
    case initialHandshakeAccept(gA: MemoryBuffer, accessHash: Int64, b: MemoryBuffer)
    case sendMessage(layer: Pifomab, id: Bezuvasad, file: Dogasisi?)
    case sendStandaloneMessage(layer: Pifomab, contents: Sefovu)
    case readMessagesContent(layer: Pifomab, actionGloballyUniqueId: Int64, globallyUniqueIds: [Int64])
    case deleteMessages(layer: Pifomab, actionGloballyUniqueId: Int64, globallyUniqueIds: [Int64])
    case screenshotMessages(layer: Pifomab, actionGloballyUniqueId: Int64, globallyUniqueIds: [Int64], messageId: Bezuvasad)
    case clearHistory(layer: Pifomab, actionGloballyUniqueId: Int64)
    case resendOperations(layer : Dobefoz, actionGloballyUniqueId: Int64, fromSeqNo: Int32, toSeqNo: Int32)
    case reportLayerSupport(layer: Pifomab, actionGloballyUniqueId: Int64, layerSupport: Int32)
    case pfsRequestKey(layer: Dobefoz, actionGloballyUniqueId: Int64, rekeySessionId: Int64, a: MemoryBuffer)
    case pfsAcceptKey(layer: Dobefoz, actionGloballyUniqueId: Int64, rekeySessionId: Int64, gA: MemoryBuffer, b: MemoryBuffer)
    case pfsAbortSession(layer: Dobefoz, actionGloballyUniqueId: Int64, rekeySessionId: Int64)
    case pfsCommitKey(layer: Dobefoz, actionGloballyUniqueId: Int64, rekeySessionId: Int64, keyFingerprint: Int64)
    case noop(layer: Dobefoz, actionGloballyUniqueId: Int64)
    case setMessageAutoremoveTimeout(layer: Pifomab, actionGloballyUniqueId: Int64, timeout: Int32, messageId: Bezuvasad)
    case terminate(reportSpam: Bool, requestRemoteHistoryRemoval: Bool)
    /// Telenok: a post-quantum payload (`TelenokPQMessage`), sent as a noop service message carrying it in the layer
    /// wrapper's `random_bytes` (see `TelenokSecretChatPQState.swift`).
    case telenokPQ(layer: Dobefoz, actionGloballyUniqueId: Int64, payload: MemoryBuffer)
    
    public init(decoder: Semiruze) {
        switch decoder.decodeInt32ForKey("r", orElse: 0) {
            case Luneluki.initialHandshakeAccept.rawValue:
                self = .initialHandshakeAccept(gA: decoder.decodeBytesForKey("g")!, accessHash: decoder.decodeInt64ForKey("h", orElse: 0), b: decoder.decodeBytesForKey("b")!)
            case Luneluki.sendMessage.rawValue:
                self = .sendMessage(layer: Pifomab(rawValue: decoder.decodeInt32ForKey("l", orElse: 0))!, id: Bezuvasad(peerId: PeerId(decoder.decodeInt64ForKey("i.p", orElse: 0)), namespace: decoder.decodeInt32ForKey("i.n", orElse: 0), id: decoder.decodeInt32ForKey("i.i", orElse: 0)), file: decoder.decodeObjectForKey("f", decoder: { Dogasisi(decoder: $0) }) as? Dogasisi)
            case Luneluki.sendStandaloneMessage.rawValue:
                self = .sendStandaloneMessage(
                    layer: Pifomab(rawValue: decoder.decodeInt32ForKey("l", orElse: 0))!,
                    contents: decoder.decodeCodable(Sefovu.self, forKey: "c") ?? Sefovu(id: 0, text: "", attributes: [], media: nil, file: nil)
                )
            case Luneluki.readMessagesContent.rawValue:
                self = .readMessagesContent(layer: Pifomab(rawValue: decoder.decodeInt32ForKey("l", orElse: 0))!, actionGloballyUniqueId: decoder.decodeInt64ForKey("i", orElse: 0), globallyUniqueIds: decoder.decodeInt64ArrayForKey("u"))
            case Luneluki.deleteMessages.rawValue:
                self = .deleteMessages(layer: Pifomab(rawValue: decoder.decodeInt32ForKey("l", orElse: 0))!, actionGloballyUniqueId: decoder.decodeInt64ForKey("i", orElse: 0), globallyUniqueIds: decoder.decodeInt64ArrayForKey("u"))
            case Luneluki.screenshotMessages.rawValue:
                self = .screenshotMessages(layer: Pifomab(rawValue: decoder.decodeInt32ForKey("l", orElse: 0))!, actionGloballyUniqueId: decoder.decodeInt64ForKey("i", orElse: 0), globallyUniqueIds: decoder.decodeInt64ArrayForKey("u"), messageId: Bezuvasad(peerId: PeerId(decoder.decodeInt64ForKey("m.p", orElse: 0)), namespace: decoder.decodeInt32ForKey("m.n", orElse: 0), id: decoder.decodeInt32ForKey("m.i", orElse: 0)))
            case Luneluki.clearHistory.rawValue:
                self = .clearHistory(layer: Pifomab(rawValue: decoder.decodeInt32ForKey("l", orElse: 0))!, actionGloballyUniqueId: decoder.decodeInt64ForKey("i", orElse: 0))
            case Luneluki.resendOperations.rawValue:
                self = .resendOperations(layer: Dobefoz(rawValue: decoder.decodeInt32ForKey("l", orElse: 0))!, actionGloballyUniqueId: decoder.decodeInt64ForKey("i", orElse: 0), fromSeqNo: decoder.decodeInt32ForKey("f", orElse: 0), toSeqNo: decoder.decodeInt32ForKey("t", orElse: 0))
            case Luneluki.reportLayerSupport.rawValue:
                self = .reportLayerSupport(layer: Pifomab(rawValue: decoder.decodeInt32ForKey("l", orElse: 0))!, actionGloballyUniqueId: decoder.decodeInt64ForKey("i", orElse: 0), layerSupport: decoder.decodeInt32ForKey("l", orElse: 0))
            case Luneluki.pfsRequestKey.rawValue:
                self = .pfsRequestKey(layer: Dobefoz(rawValue: decoder.decodeInt32ForKey("l", orElse: 0))!, actionGloballyUniqueId: decoder.decodeInt64ForKey("i", orElse: 0), rekeySessionId: decoder.decodeInt64ForKey("s", orElse: 0), a: decoder.decodeBytesForKey("a")!)
            case Luneluki.pfsAcceptKey.rawValue:
                self = .pfsAcceptKey(layer: Dobefoz(rawValue: decoder.decodeInt32ForKey("l", orElse: 0))!, actionGloballyUniqueId: decoder.decodeInt64ForKey("i", orElse: 0), rekeySessionId: decoder.decodeInt64ForKey("s", orElse: 0), gA: decoder.decodeBytesForKey("g")!, b: decoder.decodeBytesForKey("b")!)
            case Luneluki.pfsAbortSession.rawValue:
                self = .pfsAbortSession(layer: Dobefoz(rawValue: decoder.decodeInt32ForKey("l", orElse: 0))!, actionGloballyUniqueId: decoder.decodeInt64ForKey("i", orElse: 0), rekeySessionId: decoder.decodeInt64ForKey("s", orElse: 0))
            case Luneluki.pfsCommitKey.rawValue:
                self = .pfsCommitKey(layer: Dobefoz(rawValue: decoder.decodeInt32ForKey("l", orElse: 0))!, actionGloballyUniqueId: decoder.decodeInt64ForKey("i", orElse: 0), rekeySessionId: decoder.decodeInt64ForKey("s", orElse: 0), keyFingerprint: decoder.decodeInt64ForKey("f", orElse: 0))
            case Luneluki.noop.rawValue:
                self = .noop(layer: Dobefoz(rawValue: decoder.decodeInt32ForKey("l", orElse: 0))!, actionGloballyUniqueId: decoder.decodeInt64ForKey("i", orElse: 0))
            case Luneluki.setMessageAutoremoveTimeout.rawValue:
                self = .setMessageAutoremoveTimeout(layer: Pifomab(rawValue: decoder.decodeInt32ForKey("l", orElse: 0))!, actionGloballyUniqueId: decoder.decodeInt64ForKey("i", orElse: 0), timeout: decoder.decodeInt32ForKey("t", orElse: 0), messageId: Bezuvasad(peerId: PeerId(decoder.decodeInt64ForKey("m.p", orElse: 0)), namespace: decoder.decodeInt32ForKey("m.n", orElse: 0), id: decoder.decodeInt32ForKey("m.i", orElse: 0)))
            case Luneluki.terminate.rawValue:
                self = .terminate(reportSpam: decoder.decodeInt32ForKey("rs", orElse: 0) != 0, requestRemoteHistoryRemoval: decoder.decodeInt32ForKey("requestRemoteHistoryRemoval", orElse: 0) != 0)
            case Luneluki.telenokPQ.rawValue:
                self = .telenokPQ(layer: Dobefoz(rawValue: decoder.decodeInt32ForKey("l", orElse: 0))!, actionGloballyUniqueId: decoder.decodeInt64ForKey("i", orElse: 0), payload: decoder.decodeBytesForKey("p")!)
            default:
                self = .noop(layer: Dobefoz(rawValue: decoder.decodeInt32ForKey("l", orElse: 0))!, actionGloballyUniqueId: 0)
                assertionFailure()
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        switch self {
            case let .initialHandshakeAccept(gA, accessHash, b):
                encoder.encodeInt32(Luneluki.initialHandshakeAccept.rawValue, forKey: "r")
                encoder.encodeBytes(gA, forKey: "g")
                encoder.encodeInt64(accessHash, forKey: "h")
                encoder.encodeBytes(b, forKey: "b")
            case let .sendMessage(layer, id, file):
                encoder.encodeInt32(Luneluki.sendMessage.rawValue, forKey: "r")
                encoder.encodeInt32(layer.rawValue, forKey: "l")
                encoder.encodeInt64(id.peerId.toInt64(), forKey: "i.p")
                encoder.encodeInt32(id.namespace, forKey: "i.n")
                encoder.encodeInt32(id.id, forKey: "i.i")
                if let file = file {
                    encoder.encodeObject(file, forKey: "f")
                } else {
                    encoder.encodeNil(forKey: "f")
                }
            case let .sendStandaloneMessage(layer, contents):
                encoder.encodeInt32(Luneluki.sendStandaloneMessage.rawValue, forKey: "r")
                encoder.encodeInt32(layer.rawValue, forKey: "l")
                encoder.encodeCodable(contents, forKey: "c")
            case let .readMessagesContent(layer, actionGloballyUniqueId, globallyUniqueIds):
                encoder.encodeInt32(Luneluki.readMessagesContent.rawValue, forKey: "r")
                encoder.encodeInt32(layer.rawValue, forKey: "l")
                encoder.encodeInt64(actionGloballyUniqueId, forKey: "i")
                encoder.encodeInt64Array(globallyUniqueIds, forKey: "u")
            case let .deleteMessages(layer, actionGloballyUniqueId, globallyUniqueIds):
                encoder.encodeInt32(Luneluki.deleteMessages.rawValue, forKey: "r")
                encoder.encodeInt32(layer.rawValue, forKey: "l")
                encoder.encodeInt64(actionGloballyUniqueId, forKey: "i")
                encoder.encodeInt64Array(globallyUniqueIds, forKey: "u")
            case let .screenshotMessages(layer, actionGloballyUniqueId, globallyUniqueIds, messageId):
                encoder.encodeInt32(Luneluki.screenshotMessages.rawValue, forKey: "r")
                encoder.encodeInt32(layer.rawValue, forKey: "l")
                encoder.encodeInt64(actionGloballyUniqueId, forKey: "i")
                encoder.encodeInt64Array(globallyUniqueIds, forKey: "u")
                encoder.encodeInt64(messageId.peerId.toInt64(), forKey: "m.p")
                encoder.encodeInt32(messageId.namespace, forKey: "m.n")
                encoder.encodeInt32(messageId.id, forKey: "m.i")
            case let .clearHistory(layer, actionGloballyUniqueId):
                encoder.encodeInt32(Luneluki.clearHistory.rawValue, forKey: "r")
                encoder.encodeInt32(layer.rawValue, forKey: "l")
                encoder.encodeInt64(actionGloballyUniqueId, forKey: "i")
            case let .resendOperations(layer, actionGloballyUniqueId, fromSeqNo, toSeqNo):
                encoder.encodeInt32(Luneluki.resendOperations.rawValue, forKey: "r")
                encoder.encodeInt32(layer.rawValue, forKey: "l")
                encoder.encodeInt64(actionGloballyUniqueId, forKey: "i")
                encoder.encodeInt32(fromSeqNo, forKey: "f")
                encoder.encodeInt32(toSeqNo, forKey: "t")
            case let .reportLayerSupport(layer, actionGloballyUniqueId, layerSupport):
                encoder.encodeInt32(Luneluki.reportLayerSupport.rawValue, forKey: "r")
                encoder.encodeInt32(layer.rawValue, forKey: "l")
                encoder.encodeInt64(actionGloballyUniqueId, forKey: "i")
                encoder.encodeInt32(layerSupport, forKey: "l")
            case let .pfsRequestKey(layer, actionGloballyUniqueId, rekeySessionId, a):
                encoder.encodeInt32(Luneluki.pfsRequestKey.rawValue, forKey: "r")
                encoder.encodeInt32(layer.rawValue, forKey: "l")
                encoder.encodeInt64(actionGloballyUniqueId, forKey: "i")
                encoder.encodeInt64(rekeySessionId, forKey: "s")
                encoder.encodeBytes(a, forKey: "a")
            case let .pfsAcceptKey(layer, actionGloballyUniqueId, rekeySessionId, gA, b):
                encoder.encodeInt32(Luneluki.pfsAcceptKey.rawValue, forKey: "r")
                encoder.encodeInt32(layer.rawValue, forKey: "l")
                encoder.encodeInt64(actionGloballyUniqueId, forKey: "i")
                encoder.encodeInt64(rekeySessionId, forKey: "s")
                encoder.encodeBytes(gA, forKey: "g")
                encoder.encodeBytes(b, forKey: "b")
            case let .pfsAbortSession(layer, actionGloballyUniqueId, rekeySessionId):
                encoder.encodeInt32(Luneluki.pfsAbortSession.rawValue, forKey: "r")
                encoder.encodeInt32(layer.rawValue, forKey: "l")
                encoder.encodeInt64(actionGloballyUniqueId, forKey: "i")
                encoder.encodeInt64(rekeySessionId, forKey: "s")
            case let .pfsCommitKey(layer, actionGloballyUniqueId, rekeySessionId, keyFingerprint):
                encoder.encodeInt32(Luneluki.pfsCommitKey.rawValue, forKey: "r")
                encoder.encodeInt32(layer.rawValue, forKey: "l")
                encoder.encodeInt64(actionGloballyUniqueId, forKey: "i")
                encoder.encodeInt64(rekeySessionId, forKey: "s")
                encoder.encodeInt64(keyFingerprint, forKey: "f")
            case let .noop(layer, actionGloballyUniqueId):
                encoder.encodeInt32(Luneluki.noop.rawValue, forKey: "r")
                encoder.encodeInt32(layer.rawValue, forKey: "l")
                encoder.encodeInt64(actionGloballyUniqueId, forKey: "i")
            case let .setMessageAutoremoveTimeout(layer, actionGloballyUniqueId, timeout, messageId):
                encoder.encodeInt32(Luneluki.setMessageAutoremoveTimeout.rawValue, forKey: "r")
                encoder.encodeInt32(layer.rawValue, forKey: "l")
                encoder.encodeInt64(actionGloballyUniqueId, forKey: "i")
                encoder.encodeInt32(timeout, forKey: "t")
                encoder.encodeInt64(messageId.peerId.toInt64(), forKey: "m.p")
                encoder.encodeInt32(messageId.namespace, forKey: "m.n")
                encoder.encodeInt32(messageId.id, forKey: "m.i")
            case let .terminate(reportSpam, requestRemoteHistoryRemoval):
                encoder.encodeInt32(Luneluki.terminate.rawValue, forKey: "r")
                encoder.encodeInt32(reportSpam ? 1 : 0, forKey: "rs")
                encoder.encodeInt32(requestRemoteHistoryRemoval ? 1 : 0, forKey: "requestRemoteHistoryRemoval")
            case let .telenokPQ(layer, actionGloballyUniqueId, payload):
                encoder.encodeInt32(Luneluki.telenokPQ.rawValue, forKey: "r")
                encoder.encodeInt32(layer.rawValue, forKey: "l")
                encoder.encodeInt64(actionGloballyUniqueId, forKey: "i")
                encoder.encodeBytes(payload, forKey: "p")
        }
    }
}

public final class Bobanida: TlkPostboxCoding {
    public let contents: Zogugumet
    public let mutable: Bool
    public let delivered: Bool
    
    public init(contents: Zogugumet, mutable: Bool, delivered: Bool) {
        self.contents = contents
        self.mutable = mutable
        self.delivered = delivered
    }
    
    public init(decoder: Semiruze) {
        self.contents = decoder.decodeObjectForKey("c", decoder: { Zogugumet(decoder: $0) }) as! Zogugumet
        self.mutable = decoder.decodeInt32ForKey("m", orElse: 0) != 0
        self.delivered = decoder.decodeInt32ForKey("d", orElse: 0) != 0
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeObject(self.contents, forKey: "c")
        encoder.encodeInt32(self.mutable ? 1 : 0, forKey: "m")
        encoder.encodeInt32(self.delivered ? 1 : 0, forKey: "d")
    }
    
    public func withUpdatedDelivered(_ delivered: Bool) -> Bobanida {
        return Bobanida(contents: self.contents, mutable: self.mutable, delivered: delivered)
    }
}
