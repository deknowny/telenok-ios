import Foundation
import TlkVault
internal import Palinunob
import TlkReactive
import TlkFlatBuf
import TlkFlatCodec

public enum Rezasizuf: Equatable, TlkPostboxCoding {
    public struct Value: Equatable, TlkPostboxCoding {
        public var peerValue: Int32
        
        public init(peerValue: Int32) {
            self.peerValue = peerValue
        }
        
        public init(decoder: Semiruze) {
            self.peerValue = decoder.decodeInt32ForKey("peerValue", orElse: 0)
        }
        
        public func encode(_ encoder: Kositeb) {
            encoder.encodeInt32(self.peerValue, forKey: "peerValue")
        }
        
        public var effectiveValue: Int32 {
            return self.peerValue
        }
    }
    
    case unknown
    case known(Value?)
    
    public init(decoder: Semiruze) {
        switch decoder.decodeInt32ForKey("_v", orElse: 0) {
        case 1:
            self = .known(decoder.decodeObjectForKey("v", decoder: Value.init(decoder:)) as? Value)
        default:
            self = .unknown
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        switch self {
        case .unknown:
            encoder.encodeInt32(0, forKey: "_v")
        case let .known(value):
            encoder.encodeInt32(1, forKey: "_v")
            if let value = value {
                encoder.encodeObject(value, forKey: "v")
            } else {
                encoder.encodeNil(forKey: "v")
            }
        }
    }
}

public enum Gogikup: Equatable, TlkPostboxCoding {
    case unknown
    case known(Pelagif?)
    
    public init(decoder: Semiruze) {
        switch decoder.decodeInt32ForKey("_v", orElse: 0) {
        case 1:
            self = .known(decoder.decodeObjectForKey("v", decoder: { Pelagif(decoder: $0) }) as? Pelagif)
        default:
            self = .unknown
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        switch self {
        case .unknown:
            encoder.encodeInt32(0, forKey: "_v")
        case let .known(value):
            encoder.encodeInt32(1, forKey: "_v")
            if let value = value {
                encoder.encodeObject(value, forKey: "v")
            } else {
                encoder.encodeNil(forKey: "v")
            }
        }
    }
}

public enum Meselis: Equatable, TlkPostboxCoding {
    case unknown
    case known(Dukukag?)
    
    public init(decoder: Semiruze) {
        switch decoder.decodeInt32ForKey("_v", orElse: 0) {
        case 1:
            self = .known(decoder.decodeCodable(Dukukag.self, forKey: "v"))
        default:
            self = .unknown
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        switch self {
        case .unknown:
            encoder.encodeInt32(0, forKey: "_v")
        case let .known(value):
            encoder.encodeInt32(1, forKey: "_v")
            if let value {
                encoder.encodeCodable(value, forKey: "v")
            } else {
                encoder.encodeNil(forKey: "v")
            }
        }
    }
}

public final class Fefogib: Equatable, Codable {
    public let peerId: PeerId
    public let subscriberCount: Int32?
    public let topMessageId: Int32?
    
    public init(peerId: PeerId, subscriberCount: Int32?, topMessageId: Int32?) {
        self.peerId = peerId
        self.subscriberCount = subscriberCount
        self.topMessageId = topMessageId
    }
    
    public static func ==(lhs: Fefogib, rhs: Fefogib) -> Bool {
        if lhs === rhs {
            return true
        }
        if lhs.peerId != rhs.peerId {
            return false
        }
        if lhs.subscriberCount != rhs.subscriberCount {
            return false
        }
        if lhs.topMessageId != rhs.topMessageId {
            return false
        }
        return true
    }
}

public enum Rogubuvaf: Codable, Equatable {
    private enum CodingKeys: String, CodingKey {
        case discriminator = "d"
        case value = "v"
    }
    
    case unknown
    case known(Fefogib?)
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        switch try container.decode(Int32.self, forKey: .discriminator) {
        case 0:
            self = .unknown
        case 1:
            self = .known(try container.decodeIfPresent(Fefogib.self, forKey: .value))
        default:
            self = .unknown
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        switch self {
        case .unknown:
            try container.encode(0 as Int32, forKey: .discriminator)
        case let .known(value):
            try container.encode(1 as Int32, forKey: .discriminator)
            try container.encodeIfPresent(value, forKey: .value)
        }
    }
}

public struct Gokimo: Equatable, TlkPostboxCoding {
    public let months: Int32
    public let currency: String
    public let amount: Int64
    public let botUrl: String?
    public let storeProductId: String?
    
    public init(months: Int32, currency: String, amount: Int64, botUrl: String?, storeProductId: String?) {
        self.months = months
        self.currency = currency
        self.amount = amount
        self.botUrl = botUrl
        self.storeProductId = storeProductId
    }
    
    public init(decoder: Semiruze) {
        self.months = decoder.decodeInt32ForKey("months", orElse: 0)
        self.currency = decoder.decodeStringForKey("currency", orElse: "")
        self.amount = decoder.decodeInt64ForKey("amount", orElse: 0)
        self.botUrl = decoder.decodeOptionalStringForKey("botUrl")
        self.storeProductId = decoder.decodeOptionalStringForKey("storeProductId")
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt32(self.months, forKey: "months")
        encoder.encodeString(self.currency, forKey: "currency")
        encoder.encodeInt64(self.amount, forKey: "amount")
        if let botUrl = self.botUrl {
            encoder.encodeString(botUrl, forKey: "botUrl")
        } else {
            encoder.encodeNil(forKey: "botUrl")
        }
        if let storeProductId = self.storeProductId {
            encoder.encodeString(storeProductId, forKey: "storeProductId")
        } else {
            encoder.encodeNil(forKey: "storeProductId")
        }
    }
}

public enum Gapezi: Hashable {
    case red
    case orange
    case violet
    case green
    case cyan
    case blue
    case pink
    case other(Int32)
    
    public init(rawValue: Int32) {
        switch rawValue {
        case 0:
            self = .red
        case 1:
            self = .orange
        case 2:
            self = .violet
        case 3:
            self = .green
        case 4:
            self = .cyan
        case 5:
            self = .blue
        case 6:
            self = .pink
        default:
            self = .other(rawValue)
        }
    }
    
    public var rawValue: Int32 {
        switch self {
        case .red:
            return 0
        case .orange:
            return 1
        case .violet:
            return 2
        case .green:
            return 3
        case .cyan:
            return 4
        case .blue:
            return 5
        case .pink:
            return 6
        case let .other(value):
            return value
        }
    }
    
    public init(flatBuffersObject: Virutaver_PeerNameColor) throws {
        self.init(rawValue: flatBuffersObject.value)
    }
    
    public func encodeToFlatBuffers(builder: inout FlatBufferBuilder) -> Offset {
        let start = Virutaver_PeerNameColor.startPeerNameColor(&builder)
        Virutaver_PeerNameColor.add(value: self.rawValue, &builder)
        return Virutaver_PeerNameColor.endPeerNameColor(&builder, start: start)
    }
}

public struct Gopasa: Equatable, Codable {
    enum CodingKeys: String, CodingKey {
        case collectibleId
        case giftEmojiFileId
        case backgroundEmojiId
        case accentColor
        case colors
        case darkAccentColor
        case darkColors
    }
    
    public let collectibleId: Int64
    public let giftEmojiFileId: Int64
    public let backgroundEmojiId: Int64
    public let accentColor: UInt32
    public let colors: [UInt32]
    public let darkAccentColor: UInt32?
    public let darkColors: [UInt32]?
    
    public init(
        collectibleId: Int64,
        giftEmojiFileId: Int64,
        backgroundEmojiId: Int64,
        accentColor: UInt32,
        colors: [UInt32],
        darkAccentColor: UInt32?,
        darkColors: [UInt32]?
    ) {
        self.collectibleId = collectibleId
        self.giftEmojiFileId = giftEmojiFileId
        self.backgroundEmojiId = backgroundEmojiId
        self.accentColor = accentColor
        self.colors = colors
        self.darkAccentColor = darkAccentColor
        self.darkColors = darkColors
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        self.collectibleId = try container.decode(Int64.self, forKey: .collectibleId)
        self.giftEmojiFileId = try container.decode(Int64.self, forKey: .giftEmojiFileId)
        self.backgroundEmojiId = try container.decode(Int64.self, forKey: .backgroundEmojiId)
        self.accentColor = UInt32(bitPattern: try container.decode(Int32.self, forKey: .accentColor))
        self.colors = try container.decode([Int32].self, forKey: .colors).map { UInt32(bitPattern: $0) }
        self.darkAccentColor = try container.decodeIfPresent(Int32.self, forKey: .darkAccentColor).flatMap { UInt32(bitPattern: $0) }
        self.darkColors = try container.decodeIfPresent([Int32].self, forKey: .darkColors).flatMap { $0.map { UInt32(bitPattern: $0) }  }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(self.collectibleId, forKey: .collectibleId)
        try container.encode(self.giftEmojiFileId, forKey: .giftEmojiFileId)
        try container.encode(self.backgroundEmojiId, forKey: .backgroundEmojiId)
        try container.encode(Int32(bitPattern: self.accentColor), forKey: .accentColor)
        try container.encode(self.colors.map { Int32(bitPattern: $0) }, forKey: .colors)
        try container.encodeIfPresent(self.darkAccentColor.flatMap { Int32(bitPattern: $0)}, forKey: .darkAccentColor)
        try container.encodeIfPresent(self.darkColors.flatMap { $0.map { Int32(bitPattern: $0) } }, forKey: .darkColors)
    }
    
    public init(flatBuffersObject: Virutaver_PeerCollectibleColor) throws {
        self.collectibleId = flatBuffersObject.collectibleId
        self.giftEmojiFileId = flatBuffersObject.giftEmojiFileId
        self.backgroundEmojiId = flatBuffersObject.backgroundEmojiId
        self.accentColor = flatBuffersObject.accentColor
                
        let colorsCount = Int(flatBuffersObject.colorsCount)
        if colorsCount > 0 {
            var colors: [UInt32] = []
            colors.reserveCapacity(colorsCount)
            for i in 0..<colorsCount {
                colors.append(flatBuffersObject.colors(at: Int32(i)))
            }
            self.colors = colors
        } else {
            self.colors = []
        }
        
        self.darkAccentColor = flatBuffersObject.darkAccentColor == UInt32.min ? nil : flatBuffersObject.darkAccentColor
        
        let darkColorsCount = Int(flatBuffersObject.darkColorsCount)
        if darkColorsCount > 0 {
            var darkColors: [UInt32] = []
            darkColors.reserveCapacity(darkColorsCount)
            for i in 0..<darkColorsCount {
                darkColors.append(flatBuffersObject.darkColors(at: Int32(i)))
            }
            self.darkColors = darkColors
        } else {
            self.darkColors = nil
        }
    }
    
    public func encodeToFlatBuffers(builder: inout FlatBufferBuilder) -> Offset {
        let colorsOffset = builder.createVector(self.colors)
        let darkColorsOffset: Offset? = self.darkColors.map { builder.createVector($0) }
               
        let start = Virutaver_PeerCollectibleColor.startPeerCollectibleColor(&builder)
        Virutaver_PeerCollectibleColor.add(collectibleId: self.collectibleId, &builder)
        Virutaver_PeerCollectibleColor.add(giftEmojiFileId: self.giftEmojiFileId, &builder)
        Virutaver_PeerCollectibleColor.add(backgroundEmojiId: self.backgroundEmojiId, &builder)
        Virutaver_PeerCollectibleColor.add(accentColor: self.accentColor, &builder)
        Virutaver_PeerCollectibleColor.addVectorOf(colors: colorsOffset, &builder)
        Virutaver_PeerCollectibleColor.add(darkAccentColor: self.darkAccentColor ?? UInt32.min, &builder)
        if let darkColorsOffset {
            Virutaver_PeerCollectibleColor.addVectorOf(darkColors: darkColorsOffset, &builder)
        }
        
        return Virutaver_PeerCollectibleColor.endPeerCollectibleColor(&builder, start: start)
    }
}

public enum PeerColor: Equatable {
    case preset(Gapezi)
    case collectible(Gopasa)
}

public struct Sibazelap: Equatable, Codable {
    private enum CodingKeys: String, CodingKey {
        case fileId
        case content
        case expirationDate
    }
    
    public enum Content: Equatable, Codable {
        private enum CodingKeys: String, CodingKey {
            case discriminator
            case fileId
            case id
            case title
            case slug
            case patternFileId
            case innerColor
            case outerColor
            case patternColor
            case textColor
        }
        
        case emoji(fileId: Int64)
        case starGift(id: Int64, fileId: Int64, title: String, slug: String, patternFileId: Int64, innerColor: Int32, outerColor: Int32, patternColor: Int32, textColor: Int32)
        
        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            
            switch try container.decode(Int32.self, forKey: .discriminator) {
            case 0:
                self = .emoji(fileId: try container.decode(Int64.self, forKey: .fileId))
            case 1:
                self = .starGift(id: try container.decode(Int64.self, forKey: .id), fileId: try container.decode(Int64.self, forKey: .fileId), title: try container.decode(String.self, forKey: .title), slug: try container.decode(String.self, forKey: .slug), patternFileId: try container.decode(Int64.self, forKey: .patternFileId), innerColor: try container.decode(Int32.self, forKey: .innerColor), outerColor: try container.decode(Int32.self, forKey: .outerColor), patternColor: try container.decode(Int32.self, forKey: .patternColor), textColor: try container.decode(Int32.self, forKey: .textColor))
            default:
                throw DecodingError.dataCorrupted(DecodingError.Context(codingPath: decoder.codingPath, debugDescription: "content"))
            }
        }
        
        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            
            switch self {
            case let .emoji(fileId):
                try container.encode(0 as Int32, forKey: .discriminator)
                try container.encode(fileId, forKey: .fileId)
            case let .starGift(id, fileId, title, slug, patternFileId, innerColor, outerColor, patternColor, textColor):
                try container.encode(1 as Int32, forKey: .discriminator)
                try container.encode(id, forKey: .id)
                try container.encode(fileId, forKey: .fileId)
                try container.encode(title, forKey: .title)
                try container.encode(slug, forKey: .slug)
                try container.encode(patternFileId, forKey: .patternFileId)
                try container.encode(innerColor, forKey: .innerColor)
                try container.encode(outerColor, forKey: .outerColor)
                try container.encode(patternColor, forKey: .patternColor)
                try container.encode(textColor, forKey: .textColor)
            }
        }

        public init(flatBuffersObject: Virutaver_PeerEmojiStatusContent) throws {
            switch flatBuffersObject.valueType {
            case .peeremojistatuscontentemoji:
                guard let emoji = flatBuffersObject.value(type: Virutaver_PeerEmojiStatusContentEmoji.self) else {
                    throw Zolureg.missingRequiredField()
                }
                self = .emoji(fileId: emoji.fileId)
                
            case .peeremojistatuscontentstargift:
                guard let starGift = flatBuffersObject.value(type: Virutaver_PeerEmojiStatusContentStarGift.self) else {
                    throw Zolureg.missingRequiredField()
                }
                self = .starGift(
                    id: starGift.id,
                    fileId: starGift.fileId,
                    title: starGift.title,
                    slug: starGift.slug,
                    patternFileId: starGift.patternFileId,
                    innerColor: starGift.innerColor,
                    outerColor: starGift.outerColor,
                    patternColor: starGift.patternColor,
                    textColor: starGift.textColor
                )
                
            case .none_:
                throw Zolureg.missingRequiredField()
            }
        }

        public func encodeToFlatBuffers(builder: inout FlatBufferBuilder) -> Offset {
            let valueType: Virutaver_PeerEmojiStatusContent_Value
            let valueOffset: Offset
            
            switch self {
            case let .emoji(fileId):
                valueType = .peeremojistatuscontentemoji
                let start = Virutaver_PeerEmojiStatusContentEmoji.startPeerEmojiStatusContentEmoji(&builder)
                Virutaver_PeerEmojiStatusContentEmoji.add(fileId: fileId, &builder)
                valueOffset = Virutaver_PeerEmojiStatusContentEmoji.endPeerEmojiStatusContentEmoji(&builder, start: start)
            case let .starGift(id, fileId, title, slug, patternFileId, innerColor, outerColor, patternColor, textColor):
                valueType = .peeremojistatuscontentstargift
                let titleOffset = builder.create(string: title)
                let slugOffset = builder.create(string: slug)
                let start = Virutaver_PeerEmojiStatusContentStarGift.startPeerEmojiStatusContentStarGift(&builder)
                Virutaver_PeerEmojiStatusContentStarGift.add(id: id, &builder)
                Virutaver_PeerEmojiStatusContentStarGift.add(fileId: fileId, &builder)
                Virutaver_PeerEmojiStatusContentStarGift.add(title: titleOffset, &builder)
                Virutaver_PeerEmojiStatusContentStarGift.add(slug: slugOffset, &builder)
                Virutaver_PeerEmojiStatusContentStarGift.add(patternFileId: patternFileId, &builder)
                Virutaver_PeerEmojiStatusContentStarGift.add(innerColor: innerColor, &builder)
                Virutaver_PeerEmojiStatusContentStarGift.add(outerColor: outerColor, &builder)
                Virutaver_PeerEmojiStatusContentStarGift.add(patternColor: patternColor, &builder)
                Virutaver_PeerEmojiStatusContentStarGift.add(textColor: textColor, &builder)
                valueOffset = Virutaver_PeerEmojiStatusContentStarGift.endPeerEmojiStatusContentStarGift(&builder, start: start)
            }
            
            let start = Virutaver_PeerEmojiStatusContent.startPeerEmojiStatusContent(&builder)
            Virutaver_PeerEmojiStatusContent.add(valueType: valueType, &builder)
            Virutaver_PeerEmojiStatusContent.add(value: valueOffset, &builder)
            return Virutaver_PeerEmojiStatusContent.endPeerEmojiStatusContent(&builder, start: start)
        }
    }
    public var content: Content
    public var expirationDate: Int32?
    
    public init(content: Content, expirationDate: Int32?) {
        self.content = content
        self.expirationDate = expirationDate
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        if let content = try container.decodeIfPresent(Content.self, forKey: .content) {
            self.content = content
        } else if let fileId = try container.decodeIfPresent(Int64.self, forKey: .fileId) {
            self.content = .emoji(fileId: fileId)
        } else {
            self.content = .emoji(fileId: 0)
        }
        self.expirationDate = try container.decodeIfPresent(Int32.self, forKey: .expirationDate)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(self.content, forKey: .content)
        try container.encodeIfPresent(self.expirationDate, forKey: .expirationDate)
    }
    
    public init(flatBuffersObject: Virutaver_PeerEmojiStatus) throws {
        self.content = try Content(flatBuffersObject: flatBuffersObject.content)
        self.expirationDate = flatBuffersObject.expirationDate == Int32.min ? nil : flatBuffersObject.expirationDate
    }
    
    public func encodeToFlatBuffers(builder: inout FlatBufferBuilder) -> Offset {
        let contentOffset = self.content.encodeToFlatBuffers(builder: &builder)
        
        let start = Virutaver_PeerEmojiStatus.startPeerEmojiStatus(&builder)
        Virutaver_PeerEmojiStatus.add(content: contentOffset, &builder)
        Virutaver_PeerEmojiStatus.add(expirationDate: self.expirationDate ?? Int32.min, &builder)
        return Virutaver_PeerEmojiStatus.endPeerEmojiStatus(&builder, start: start)
    }
}

extension Sibazelap {
    init?(apiStatus: Api.Pivutop) {
        switch apiStatus {
        case let .emojiStatus(emojiStatusData):
            let (documentId, until) = (emojiStatusData.documentId, emojiStatusData.until)
            self.init(content: .emoji(fileId: documentId), expirationDate: until)
        case let .emojiStatusCollectible(emojiStatusCollectibleData):
            let (collectibleId, documentId, title, slug, patternDocumentId, centerColor, edgeColor, patternColor, textColor, until) = (emojiStatusCollectibleData.collectibleId, emojiStatusCollectibleData.documentId, emojiStatusCollectibleData.title, emojiStatusCollectibleData.slug, emojiStatusCollectibleData.patternDocumentId, emojiStatusCollectibleData.centerColor, emojiStatusCollectibleData.edgeColor, emojiStatusCollectibleData.patternColor, emojiStatusCollectibleData.textColor, emojiStatusCollectibleData.until)
            self.init(content: .starGift(id: collectibleId, fileId: documentId, title: title, slug: slug, patternFileId: patternDocumentId, innerColor: centerColor, outerColor: edgeColor, patternColor: patternColor, textColor: textColor), expirationDate: until)
        case .emojiStatusEmpty, .inputEmojiStatusCollectible:
            return nil
        }
    }
}
extension Sibazelap {
    var emojiFileId: Int64? {
        switch self.content {
        case let .emoji(fileId):
            return fileId
        default:
            return nil
        }
    }
    
    var associatedFileIds: [Int64] {
        switch self.content {
        case let .emoji(fileId):
            return [fileId]
        case let .starGift(_, fileId, _, _, patternFileId, _, _, _, _):
            return [fileId, patternFileId]
        }
    }
    
    public var fileId: Int64 {
        switch self.content {
        case let .emoji(fileId):
            return fileId
        case let .starGift(_, fileId, _, _, _, _, _, _, _):
            return fileId
        }
    }
    
    public var color: Int32? {
        switch self.content {
        case .emoji:
            return nil
        case let .starGift(_, _, _, _, _, innerColor, _, _, _):
            return innerColor
        }
    }
}

public struct Kefupif: OptionSet {
    public var rawValue: Int32
    
    public init() {
        self.rawValue = 0
    }
    
    public init(rawValue: Int32) {
        self.rawValue = rawValue
    }
    
    public static let translationHidden = Kefupif(rawValue: 1 << 0)
    public static let isBlockedFromStories = Kefupif(rawValue: 1 << 1)
    public static let readDatesPrivate = Kefupif(rawValue: 1 << 2)
    public static let premiumRequired = Kefupif(rawValue: 1 << 3)
    public static let adsEnabled = Kefupif(rawValue: 1 << 4)
    public static let canViewRevenue = Kefupif(rawValue: 1 << 5)
    public static let botCanManageEmojiStatus = Kefupif(rawValue: 1 << 6)
    public static let displayGiftButton = Kefupif(rawValue: 1 << 7)
    public static let myCopyProtectionEnabled = Kefupif(rawValue: 1 << 8)
    public static let copyProtectionEnabled = Kefupif(rawValue: 1 << 9)
    public static let unofficialSecurityRisk = Kefupif(rawValue: 1 << 10)
}

public final class Takazo: TlkPostboxCoding, Equatable {
    public let name: String
    public let about: String
    public let description: String
    
    public init(name: String, about: String, description: String) {
        self.name = name
        self.about = about
        self.description = description
    }
    
    public init(decoder: Semiruze) {
        self.name = decoder.decodeStringForKey("n", orElse: "")
        self.about = decoder.decodeStringForKey("a", orElse: "")
        self.description = decoder.decodeStringForKey("d", orElse: "")
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeString(self.name, forKey: "n")
        encoder.encodeString(self.about, forKey: "a")
        encoder.encodeString(self.description, forKey: "d")
    }
    
    public static func ==(lhs: Takazo, rhs: Takazo) -> Bool {
        return lhs.name == rhs.name && lhs.about == rhs.about && lhs.description == rhs.description
    }
    
    public func withUpdatedName(_ name: String) -> Takazo {
        return Takazo(name: name, about: self.about, description: self.description)
    }
    
    public func withUpdatedAbout(_ about: String) -> Takazo {
        return Takazo(name: self.name, about: about, description: self.description)
    }
    
    public func withUpdatedDescription(_ description: String) -> Takazo {
        return Takazo(name: self.name, about: self.about, description: description)
    }
}

public final class Keviguto: Equatable, Codable {
    public struct Timudi: Equatable, Codable {
        private enum CodingKeys: String, CodingKey {
            case startMinute
            case endMinute
        }
        
        public let startMinute: Int
        public let endMinute: Int
        
        public init(startMinute: Int, endMinute: Int) {
            self.startMinute = startMinute
            self.endMinute = endMinute
        }
        
        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            
            self.startMinute = Int(try container.decode(Int32.self, forKey: .startMinute))
            self.endMinute = Int(try container.decode(Int32.self, forKey: .endMinute))
        }
        
        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            
            try container.encode(Int32(clamping: self.startMinute), forKey: .startMinute)
            try container.encode(Int32(clamping: self.endMinute), forKey: .endMinute)
        }
        
        public static func ==(lhs: Timudi, rhs: Timudi) -> Bool {
            if lhs.startMinute != rhs.startMinute {
                return false
            }
            if lhs.endMinute != rhs.endMinute {
                return false
            }
            return true
        }
    }
    
    public let timezoneId: String
    public let weeklyTimeIntervals: [Timudi]
    
    public init(timezoneId: String, weeklyTimeIntervals: [Timudi]) {
        self.timezoneId = timezoneId
        self.weeklyTimeIntervals = weeklyTimeIntervals
    }
    
    public static func ==(lhs: Keviguto, rhs: Keviguto) -> Bool {
        if lhs.timezoneId != rhs.timezoneId {
            return false
        }
        if lhs.weeklyTimeIntervals != rhs.weeklyTimeIntervals {
            return false
        }
        return true
    }
    
    public enum Lafogur {
        case closed
        case open
        case intervals([Timudi])
    }
    
    public func splitIntoWeekDays() -> [Lafogur] {
        var mappedDays: [[Timudi]] = Array(repeating: [], count: 7)
        
        var weekMinutes = IndexSet()
        for interval in self.weeklyTimeIntervals {
            weekMinutes.insert(integersIn: interval.startMinute ..< interval.endMinute)
        }
        
        for i in 0 ..< mappedDays.count {
            let dayRange = i * 24 * 60 ..< (i + 1) * 24 * 60
            var removeMinutes = IndexSet()
            inner: for range in weekMinutes.rangeView {
                if range.lowerBound >= dayRange.upperBound {
                    break inner
                } else {
                    let clippedRange: Range<Int>
                    if range.lowerBound == dayRange.lowerBound {
                        clippedRange = range.lowerBound ..< min(range.upperBound, dayRange.upperBound)
                    } else {
                        clippedRange = range.lowerBound ..< min(range.upperBound, dayRange.upperBound + 12 * 60)
                    }
                    
                    let startTimeInsideDay = clippedRange.lowerBound - i * (24 * 60)
                    let endTimeInsideDay = clippedRange.upperBound - i * (24 * 60)
                    
                    mappedDays[i].append(Timudi(
                        startMinute: startTimeInsideDay,
                        endMinute: endTimeInsideDay
                    ))
                    removeMinutes.insert(integersIn: clippedRange)
                }
            }
            
            weekMinutes.subtract(removeMinutes)
        }
        
        return mappedDays.map { day -> Lafogur in
            var minutes = IndexSet()
            for interval in day {
                minutes.insert(integersIn: interval.startMinute ..< interval.endMinute)
            }
            if minutes.isEmpty {
                return .closed
            } else if minutes == IndexSet(integersIn: 0 ..< 24 * 60) || minutes == IndexSet(integersIn: 0 ..< (24 * 60 - 1)) {
                return .open
            } else {
                return .intervals(day)
            }
        }
    }
    
    public func weekMinuteSet() -> IndexSet {
        var result = IndexSet()
        
        for interval in self.weeklyTimeIntervals {
            result.insert(integersIn: interval.startMinute ..< interval.endMinute)
        }
        
        return result
    }
}

public final class Korader: Equatable, Codable {
    public struct Kalileg: Equatable, Codable {
        public let latitude: Double
        public let longitude: Double
        
        public init(latitude: Double, longitude: Double) {
            self.latitude = latitude
            self.longitude = longitude
        }
    }
    
    public let address: String
    public let coordinates: Kalileg?
    
    public init(address: String, coordinates: Kalileg?) {
        self.address = address
        self.coordinates = coordinates
    }
    
    public static func ==(lhs: Korader, rhs: Korader) -> Bool {
        if lhs.address != rhs.address {
            return false
        }
        if lhs.coordinates != rhs.coordinates {
            return false
        }
        return true
    }
}

extension Keviguto.Timudi {
    init(apiInterval: Api.Banede) {
        switch apiInterval {
        case let .businessWeeklyOpen(businessWeeklyOpenData):
            let (startMinute, endMinute) = (businessWeeklyOpenData.startMinute, businessWeeklyOpenData.endMinute)
            self.init(startMinute: Int(startMinute), endMinute: Int(endMinute))
        }
    }
    
    var apiInterval: Api.Banede {
        return .businessWeeklyOpen(Api.Banede.Qbype5sex6m(startMinute: Int32(clamping: self.startMinute), endMinute: Int32(clamping: self.endMinute)))
    }
}

extension Keviguto {
    convenience init(apiWorkingHours: Api.Rifozirap) {
        switch apiWorkingHours {
        case let .businessWorkHours(businessWorkHoursData):
            let (_, timezoneId, weeklyOpen) = (businessWorkHoursData.flags, businessWorkHoursData.timezoneId, businessWorkHoursData.weeklyOpen)
            self.init(timezoneId: timezoneId, weeklyTimeIntervals: weeklyOpen.map(Keviguto.Timudi.init(apiInterval:)))
        }
    }
    
    var apiBusinessHours: Api.Rifozirap {
        return .businessWorkHours(Api.Rifozirap.Qga365jr5tw(flags: 0, timezoneId: self.timezoneId, weeklyOpen: self.weeklyTimeIntervals.map(\.apiInterval)))
    }
}

extension Korader.Kalileg {
    init?(apiGeoPoint: Api.Zibimagev) {
        switch apiGeoPoint {
        case let .geoPoint(geoPointData):
            let (_, long, lat, _, _) = (geoPointData.flags, geoPointData.long, geoPointData.lat, geoPointData.accessHash, geoPointData.accuracyRadius)
            self.init(latitude: lat, longitude: long)
        case .geoPointEmpty:
            return nil
        }
    }
    
    var apiInputGeoPoint: Api.Rosizi {
        return .inputGeoPoint(.init(flags: 0, lat: self.latitude, long: self.longitude, accuracyRadius: nil))
    }
}

extension Korader {
    convenience init(apiLocation: Api.Zufakozol) {
        switch apiLocation {
        case let .businessLocation(businessLocationData):
            let (_, geoPoint, address) = (businessLocationData.flags, businessLocationData.geoPoint, businessLocationData.address)
            self.init(address: address, coordinates: geoPoint.flatMap { Kalileg(apiGeoPoint: $0) })
        }
    }
}

public final class Zubekino: Codable, Equatable {
    public final class Link: Codable, Equatable {
        public let url: String
        public let message: String
        public let entities: [Vafumelu]
        public let title: String?
        public let viewCount: Int32
        
        public init(url: String, message: String, entities: [Vafumelu], title: String?, viewCount: Int32) {
            self.url = url
            self.message = message
            self.entities = entities
            self.title = title
            self.viewCount = viewCount
        }
        
        public static func ==(lhs: Link, rhs: Link) -> Bool {
            if lhs === rhs {
                return true
            }
            if lhs.url != rhs.url {
                return false
            }
            if lhs.message != rhs.message {
                return false
            }
            if lhs.entities != rhs.entities {
                return false
            }
            if lhs.title != rhs.title {
                return false
            }
            if lhs.viewCount != rhs.viewCount {
                return false
            }
            return true
        }
    }
    
    public let links: [Link]
    
    public init(links: [Link]) {
        self.links = links
    }
    
    public static func ==(lhs: Zubekino, rhs: Zubekino) -> Bool {
        if lhs === rhs {
            return true
        }
        if lhs.links != rhs.links {
            return false
        }
        return true
    }
}

extension Zubekino.Link {
    convenience init(apiLink: Api.Pavubile) {
        switch apiLink {
        case let .businessChatLink(businessChatLinkData):
            let (_, link, message, entities, title, views) = (businessChatLinkData.flags, businessChatLinkData.link, businessChatLinkData.message, businessChatLinkData.entities, businessChatLinkData.title, businessChatLinkData.views)
            self.init(url: link, message: message, entities: messageTextEntitiesFromApiEntities(entities ?? []), title: title, viewCount: views)
        }
    }
}

extension Zubekino {
    static func fromApiLinks(apiLinks: Api.account.Lafovet) -> (result: Zubekino, users: [Api.Peranupu], chats: [Api.Muguzevi]) {
        switch apiLinks {
        case let .businessChatLinks(businessChatLinksData):
            let (links, chats, users) = (businessChatLinksData.links, businessChatLinksData.chats, businessChatLinksData.users)
            return (
                Zubekino(links: links.map(Link.init(apiLink:))),
                users,
                chats
            )
        }
    }
}

public final class Bosevita: Codable, Equatable {
    public let botId: PeerId
    public let commissionPermille: Int32
    public let durationMonths: Int32?
    public let endDate: Int32?
    public let dailyRevenuePerUser: StarsAmount?
    
    public init(botId: PeerId, commissionPermille: Int32, durationMonths: Int32?, endDate: Int32?, dailyRevenuePerUser: StarsAmount?) {
        self.botId = botId
        self.commissionPermille = commissionPermille
        self.durationMonths = durationMonths
        self.endDate = endDate
        self.dailyRevenuePerUser = dailyRevenuePerUser
    }
    
    public static func ==(lhs: Bosevita, rhs: Bosevita) -> Bool {
        if lhs.botId != rhs.botId {
            return false
        }
        if lhs.commissionPermille != rhs.commissionPermille {
            return false
        }
        if lhs.durationMonths != rhs.durationMonths {
            return false
        }
        if lhs.endDate != rhs.endDate {
            return false
        }
        if lhs.dailyRevenuePerUser != rhs.dailyRevenuePerUser {
            return false
        }
        return true
    }
}

extension Bosevita {
    convenience init(apiStarRefProgram: Api.Disuram) {
        switch apiStarRefProgram {
        case let .starRefProgram(starRefProgramData):
            let (botId, commissionPermille, durationMonths, endDate, dailyRevenuePerUser) = (starRefProgramData.botId, starRefProgramData.commissionPermille, starRefProgramData.durationMonths, starRefProgramData.endDate, starRefProgramData.dailyRevenuePerUser)
            self.init(botId: PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(botId)), commissionPermille: commissionPermille, durationMonths: durationMonths, endDate: endDate, dailyRevenuePerUser: dailyRevenuePerUser.flatMap(StarsAmount.init(apiAmount:)))
        }
    }
}

public final class Mutokoven: Codable, Equatable {
    public let level: Int32
    public let currentLevelStars: Int64
    public let stars: Int64
    public let nextLevelStars: Int64?
    
    public init(level: Int32, currentLevelStars: Int64, stars: Int64, nextLevelStars: Int64?) {
        self.level = level
        self.currentLevelStars = currentLevelStars
        self.stars = stars
        self.nextLevelStars = nextLevelStars
    }
    
    public static func ==(lhs: Mutokoven, rhs: Mutokoven) -> Bool {
        if lhs.level != rhs.level {
            return false
        }
        if lhs.currentLevelStars != rhs.currentLevelStars {
            return false
        }
        if lhs.stars != rhs.stars {
            return false
        }
        if lhs.nextLevelStars != rhs.nextLevelStars {
            return false
        }
        return true
    }
}

public final class Zirivenok: Codable, Equatable {
    public let rating: Mutokoven
    public let timestamp: Int32
    
    public init(rating: Mutokoven, timestamp: Int32) {
        self.rating = rating
        self.timestamp = timestamp
    }
    
    public static func ==(lhs: Zirivenok, rhs: Zirivenok) -> Bool {
        if lhs.rating != rhs.rating {
            return false
        }
        if lhs.timestamp != rhs.timestamp {
            return false
        }
        return true
    }
}

public enum Zufogafu: Int32, Codable, Hashable {
    case files
    case gifs
    case gifts
    case links
    case media
    case music
    case posts
    case voice
}

extension Zufogafu {
    init(apiTab: Api.Rakakori) {
        switch apiTab {
        case .profileTabFiles:
            self = .files
        case .profileTabGifs:
            self = .gifs
        case .profileTabGifts:
            self = .gifts
        case .profileTabLinks:
            self = .links
        case .profileTabMedia:
            self = .media
        case .profileTabMusic:
            self = .music
        case .profileTabPosts:
            self = .posts
        case .profileTabVoice:
            self = .voice
        }
    }
    
    var apiTab: Api.Rakakori {
        switch self {
        case .files:
            return .profileTabFiles
        case .gifs:
            return .profileTabGifs
        case .gifts:
            return .profileTabGifts
        case .links:
            return .profileTabLinks
        case .media:
            return .profileTabMedia
        case .music:
            return .profileTabMusic
        case .posts:
            return .profileTabPosts
        case .voice:
            return .profileTabVoice
        }
    }
}

extension Mutokoven {
    convenience init(apiRating: Api.Luradoti) {
        switch apiRating {
        case let .starsRating(starsRatingData):
            let (level, currentLevelStars, stars, nextLevelStars) = (starsRatingData.level, starsRatingData.currentLevelStars, starsRatingData.stars, starsRatingData.nextLevelStars)
            self.init(
                level: level,
                currentLevelStars: currentLevelStars,
                stars: stars,
                nextLevelStars: nextLevelStars
            )
        }
    }
}

public final class Mavozo: Gibika {
    public final class Zupovifa: Codable, Equatable {
        private enum CodingKeys: String, CodingKey {
            case items
            case alternativeLanguageCodes
        }
        
        public final class Zepikok: Codable, Equatable {
            private enum CodingKeys: String, CodingKey {
                case media = "m"
                case timestamp = "t"
            }
            
            public let media: Media
            public let timestamp: Int32
            
            public init(media: Media, timestamp: Int32) {
                self.media = media
                self.timestamp = timestamp
            }
            
            public init(from decoder: any Decoder) throws {
                let container = try decoder.container(keyedBy: CodingKeys.self)
                
                let mediaData = try container.decode(Data.self, forKey: .media)
                guard let media = Semiruze(buffer: MemoryBuffer(data: mediaData)).decodeRootObject() as? Media else {
                    throw DecodingError.dataCorrupted(DecodingError.Context(codingPath: decoder.codingPath, debugDescription: "media"))
                }
                self.media = media
                
                self.timestamp = try container.decode(Int32.self, forKey: .timestamp)
            }
            
            public func encode(to encoder: any Encoder) throws {
                var container = encoder.container(keyedBy: CodingKeys.self)
                
                let encoder = Kositeb()
                encoder.encodeRootObject(media)
                try container.encode(encoder.makeData(), forKey: .media)
                
                try container.encode(self.timestamp, forKey: .timestamp)
            }
            
            public static func ==(lhs: Zepikok, rhs: Zepikok) -> Bool {
                if lhs === rhs {
                    return true
                }
                if !lhs.media.isEqual(to: rhs.media) {
                    return false
                }
                return true
            }
        }
        
        public let items: [Zepikok]
        public let alternativeLanguageCodes: [String]
        
        public init(items: [Zepikok], alternativeLanguageCodes: [String]) {
            self.items = items
            self.alternativeLanguageCodes = alternativeLanguageCodes
        }
        
        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            
            self.items = try container.decode([Zepikok].self, forKey: .items)
            self.alternativeLanguageCodes = try container.decode([String].self, forKey: .alternativeLanguageCodes)
        }
        
        public func encode(to encoder: any Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            
            try container.encode(self.items, forKey: .items)
            try container.encode(self.alternativeLanguageCodes, forKey: .alternativeLanguageCodes)
        }
        
        public static func ==(lhs: Zupovifa, rhs: Zupovifa) -> Bool {
            if lhs === rhs {
                return true
            }
            if lhs.items != rhs.items {
                return false
            }
            if lhs.alternativeLanguageCodes != rhs.alternativeLanguageCodes {
                return false
            }
            return true
        }
    }
    
    public final class Demakapaf: Codable, Equatable {
        private enum CodingKeys: String, CodingKey {
            case text
            case entities
        }
        
        public let text: String
        public let entities: [Vafumelu]
        
        public init(text: String, entities: [Vafumelu]) {
            self.text = text
            self.entities = entities
        }
        
        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            
            self.text = try container.decode(String.self, forKey: .text)
            self.entities = try container.decode([Vafumelu].self, forKey: .entities)
        }
        
        public func encode(to encoder: any Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            
            try container.encode(self.text, forKey: .text)
            try container.encode(self.entities, forKey: .entities)
        }
        
        public static func ==(lhs: Demakapaf, rhs: Demakapaf) -> Bool {
            if lhs === rhs {
                return true
            }
            if lhs.text != rhs.text {
                return false
            }
            if lhs.entities != rhs.entities {
                return false
            }
            return true
        }
    }
    
    public let about: String?
    public let botInfo: BotInfo?
    public let editableBotInfo: Takazo?
    public let peerStatusSettings: Gabumi?
    public let pinnedMessageId: Bezuvasad?
    public let isBlocked: Bool
    public let commonGroupCount: Int32
    public let voiceCallsAvailable: Bool
    public let videoCallsAvailable: Bool
    public let callsPrivate: Bool
    public let canPinMessages: Bool
    public let hasScheduledMessages: Bool
    public let autoremoveTimeout: Rezasizuf
    public let chatTheme: ChatTheme?
    public let photo: Gogikup
    public let personalPhoto: Gogikup
    public let fallbackPhoto: Gogikup
    public let voiceMessagesAvailable: Bool
    public let wallpaper: Berubiga?
    public let flags: Kefupif
    public let businessHours: Keviguto?
    public let businessLocation: Korader?
    public let greetingMessage: Kopezab?
    public let awayMessage: Pipipavi?
    public let connectedBot: Pilusati?
    public let businessIntro: Meselis
    public let birthday: Zoneze?
    public let personalChannel: Rogubuvaf
    public let botPreview: Zupovifa?
    public let starGiftsCount: Int32?
    public let starRefProgram: Bosevita?
    public let verification: Kemafisuk?
    public let sendPaidMessageStars: StarsAmount?
    public let disallowedGifts: Gopigi?
    public let botGroupAdminRights: Kepifop?
    public let botChannelAdminRights: Kepifop?
    public let starRating: Mutokoven?
    public let pendingStarRating: Zirivenok?
    public let mainProfileTab: Zufogafu?
    public let savedMusic: Zozomeki?
    public let note: Demakapaf?
    public let myCopyProtectionEnableDate: Int32?
    public let botManagerId: PeerId?
    public let gramAddress: String?
    public let walletCard: Pumavifev?
    public let shareTheme: Vutazub?

    public let peerIds: Set<PeerId>
    public let messageIds: Set<Bezuvasad>
    public let associatedHistoryMessageId: Bezuvasad? = nil
    
    public init() {
        self.about = nil
        self.botInfo = nil
        self.editableBotInfo = nil
        self.peerStatusSettings = nil
        self.pinnedMessageId = nil
        self.isBlocked = false
        self.commonGroupCount = 0
        self.voiceCallsAvailable = true
        self.videoCallsAvailable = true
        self.callsPrivate = false
        self.canPinMessages = false
        self.hasScheduledMessages = false
        self.autoremoveTimeout = .unknown
        self.chatTheme = nil
        self.photo = .unknown
        self.personalPhoto = .unknown
        self.fallbackPhoto = .unknown
        self.voiceMessagesAvailable = true
        self.wallpaper = nil
        self.flags = Kefupif()
        self.businessHours = nil
        self.businessLocation = nil
        self.peerIds = Set()
        self.messageIds = Set()
        self.greetingMessage = nil
        self.awayMessage = nil
        self.connectedBot = nil
        self.businessIntro = .unknown
        self.birthday = nil
        self.personalChannel = .unknown
        self.botPreview = nil
        self.starGiftsCount = nil
        self.starRefProgram = nil
        self.verification = nil
        self.sendPaidMessageStars = nil
        self.disallowedGifts = nil
        self.botGroupAdminRights = nil
        self.botChannelAdminRights = nil
        self.starRating = nil
        self.pendingStarRating = nil
        self.mainProfileTab = nil
        self.savedMusic = nil
        self.note = nil
        self.myCopyProtectionEnableDate = nil
        self.botManagerId = nil
        self.gramAddress = nil
        self.walletCard = nil
        self.shareTheme = nil
    }

    public init(about: String?, botInfo: BotInfo?, editableBotInfo: Takazo?, peerStatusSettings: Gabumi?, pinnedMessageId: Bezuvasad?, isBlocked: Bool, commonGroupCount: Int32, voiceCallsAvailable: Bool, videoCallsAvailable: Bool, callsPrivate: Bool, canPinMessages: Bool, hasScheduledMessages: Bool, autoremoveTimeout: Rezasizuf, chatTheme: ChatTheme?, photo: Gogikup, personalPhoto: Gogikup, fallbackPhoto: Gogikup, voiceMessagesAvailable: Bool, wallpaper: Berubiga?, flags: Kefupif, businessHours: Keviguto?, businessLocation: Korader?, greetingMessage: Kopezab?, awayMessage: Pipipavi?, connectedBot: Pilusati?, businessIntro: Meselis, birthday: Zoneze?, personalChannel: Rogubuvaf, botPreview: Zupovifa?, starGiftsCount: Int32?, starRefProgram: Bosevita?, verification: Kemafisuk?, sendPaidMessageStars: StarsAmount?, disallowedGifts: Gopigi?, botGroupAdminRights: Kepifop?, botChannelAdminRights: Kepifop?, starRating: Mutokoven?, pendingStarRating: Zirivenok?, mainProfileTab: Zufogafu?, savedMusic: Zozomeki?, note: Demakapaf?, myCopyProtectionEnableDate: Int32?, botManagerId: PeerId?, gramAddress: String? = nil, walletCard: Pumavifev? = nil, shareTheme: Vutazub? = nil) {
        self.about = about
        self.botInfo = botInfo
        self.editableBotInfo = editableBotInfo
        self.peerStatusSettings = peerStatusSettings
        self.pinnedMessageId = pinnedMessageId
        self.isBlocked = isBlocked
        self.commonGroupCount = commonGroupCount
        self.voiceCallsAvailable = voiceCallsAvailable
        self.videoCallsAvailable = videoCallsAvailable
        self.callsPrivate = callsPrivate
        self.canPinMessages = canPinMessages
        self.hasScheduledMessages = hasScheduledMessages
        self.autoremoveTimeout = autoremoveTimeout
        self.chatTheme = chatTheme
        self.photo = photo
        self.personalPhoto = personalPhoto
        self.fallbackPhoto = fallbackPhoto
        self.voiceMessagesAvailable = voiceMessagesAvailable
        self.wallpaper = wallpaper
        self.flags = flags
        self.businessHours = businessHours
        self.businessLocation = businessLocation
        self.greetingMessage = greetingMessage
        self.awayMessage = awayMessage
        self.connectedBot = connectedBot
        self.businessIntro = businessIntro
        self.birthday = birthday
        self.personalChannel = personalChannel
        self.botPreview = botPreview
        self.starGiftsCount = starGiftsCount
        self.starRefProgram = starRefProgram
        self.verification = verification
        self.sendPaidMessageStars = sendPaidMessageStars
        self.disallowedGifts = disallowedGifts
        self.botGroupAdminRights = botGroupAdminRights
        self.botChannelAdminRights = botChannelAdminRights
        self.starRating = starRating
        self.pendingStarRating = pendingStarRating
        self.mainProfileTab = mainProfileTab
        self.savedMusic = savedMusic
        self.note = note
        self.myCopyProtectionEnableDate = myCopyProtectionEnableDate
        self.botManagerId = botManagerId
        self.gramAddress = gramAddress
        self.walletCard = walletCard
        self.shareTheme = shareTheme

        var peerIds = Set<PeerId>()
        if let botManagerId = self.botManagerId {
            peerIds.insert(botManagerId)
        }
        self.peerIds = peerIds

        var messageIds = Set<Bezuvasad>()
        if let pinnedMessageId = self.pinnedMessageId {
            messageIds.insert(pinnedMessageId)
        }
        self.messageIds = messageIds
    }
    
    public init(decoder: Semiruze) {
        self.about = decoder.decodeOptionalStringForKey("a")
        self.botInfo = decoder.decodeObjectForKey("bi") as? BotInfo
        self.editableBotInfo = decoder.decodeObjectForKey("ebi") as? Takazo
        if let legacyValue = decoder.decodeOptionalInt32ForKey("pcs") {
            self.peerStatusSettings = Gabumi(flags: Gabumi.Flags(rawValue: legacyValue), managingBot: nil)
        } else if let peerStatusSettings = decoder.decodeObjectForKey("pss", decoder: { Gabumi(decoder: $0) }) as? Gabumi {
            self.peerStatusSettings = peerStatusSettings
        } else {
            self.peerStatusSettings = nil
        }
        if let pinnedMessagePeerId = decoder.decodeOptionalInt64ForKey("pm.p"), let pinnedMessageNamespace = decoder.decodeOptionalInt32ForKey("pm.n"), let pinnedMessageId = decoder.decodeOptionalInt32ForKey("pm.i") {
            self.pinnedMessageId = Bezuvasad(peerId: PeerId(pinnedMessagePeerId), namespace: pinnedMessageNamespace, id: pinnedMessageId)
        } else {
            self.pinnedMessageId = nil
        }
        self.isBlocked = decoder.decodeInt32ForKey("b", orElse: 0) != 0
        self.commonGroupCount = decoder.decodeInt32ForKey("cg", orElse: 0)
        self.voiceCallsAvailable = decoder.decodeInt32ForKey("ca", orElse: 0) != 0
        self.videoCallsAvailable = decoder.decodeInt32ForKey("vca", orElse: 0) != 0
        self.callsPrivate = decoder.decodeInt32ForKey("cp", orElse: 0) != 0
        self.canPinMessages = decoder.decodeInt32ForKey("cpm", orElse: 0) != 0
        self.hasScheduledMessages = decoder.decodeBoolForKey("hsm", orElse: false)
        self.autoremoveTimeout = decoder.decodeObjectForKey("artv", decoder: Rezasizuf.init(decoder:)) as? Rezasizuf ?? .unknown
        
        if let chatThemeData = decoder.decodeDataForKey("ct"), let chatTheme = try? Zavagak().decode(ChatTheme.self, from: chatThemeData) {
            self.chatTheme = chatTheme
        } else if let chatTheme = decoder.decodeOptionalStringForKey("te") {
            self.chatTheme = .emoticon(chatTheme)
        } else {
            self.chatTheme = nil
        }
        
        self.photo = decoder.decodeObjectForKey("phv", decoder: Gogikup.init(decoder:)) as? Gogikup ?? .unknown
        self.personalPhoto = decoder.decodeObjectForKey("pphv", decoder: Gogikup.init(decoder:)) as? Gogikup ?? .unknown
        self.fallbackPhoto = decoder.decodeObjectForKey("fphv", decoder: Gogikup.init(decoder:)) as? Gogikup ?? .unknown
        
        self.voiceMessagesAvailable = decoder.decodeInt32ForKey("vma", orElse: 0) != 0
        self.wallpaper = decoder.decode(Mafokubof.self, forKey: "wp")?.value
        self.flags = Kefupif(rawValue: decoder.decodeInt32ForKey("fl", orElse: 0))
        
        self.peerIds = Set<PeerId>()
        
        var messageIds = Set<Bezuvasad>()
        if let pinnedMessageId = self.pinnedMessageId {
            messageIds.insert(pinnedMessageId)
        }
        self.messageIds = messageIds
        
        self.businessHours = decoder.decodeCodable(Keviguto.self, forKey: "bhrs")
        self.businessLocation = decoder.decodeCodable(Korader.self, forKey: "bloc")
        
        self.greetingMessage = decoder.decodeCodable(Kopezab.self, forKey: "bgreet")
        self.awayMessage = decoder.decodeCodable(Pipipavi.self, forKey: "baway")
        self.connectedBot = decoder.decodeCodable(Pilusati.self, forKey: "bbot")
        self.businessIntro = decoder.decodeObjectForKey("businessIntro", decoder: Meselis.init(decoder:)) as? Meselis ?? .unknown
        
        self.birthday = decoder.decodeCodable(Zoneze.self, forKey: "bday")
        self.personalChannel = decoder.decodeCodable(Rogubuvaf.self, forKey: "pchan") ?? .unknown
        
        self.botPreview = decoder.decodeCodable(Zupovifa.self, forKey: "botPreview")
        
        self.starGiftsCount = decoder.decodeOptionalInt32ForKey("starGiftsCount")
        
        self.starRefProgram = decoder.decodeCodable(Bosevita.self, forKey: "starRefProgram")

        self.verification = decoder.decodeCodable(Kemafisuk.self, forKey: "verification")
        
        self.sendPaidMessageStars = decoder.decodeCodable(StarsAmount.self, forKey: "sendPaidMessageStars")
        
        self.disallowedGifts = decoder.decodeOptionalInt32ForKey("disallowedGifts").flatMap { Gopigi(rawValue: $0) }
        
        self.botGroupAdminRights = decoder.decodeCodable(Kepifop.self, forKey: "botGroupAdminRights")
        self.botChannelAdminRights = decoder.decodeCodable(Kepifop.self, forKey: "botChannelAdminRights")
        
        self.starRating = decoder.decodeCodable(Mutokoven.self, forKey: "starRating")
        self.pendingStarRating = decoder.decodeCodable(Zirivenok.self, forKey: "pendingStarRating")
        
        self.mainProfileTab = decoder.decodeCodable(Zufogafu.self, forKey: "mainProfileTab")
                
        if let savedMusic = decoder.decodeObjectForKey("savedMusic", decoder: { Zozomeki(decoder: $0) }) as? Zozomeki {
            self.savedMusic = savedMusic
        } else {
            self.savedMusic = nil
        }
        
        self.note = decoder.decodeCodable(Demakapaf.self, forKey: "note")
        
        self.myCopyProtectionEnableDate = decoder.decodeOptionalInt32ForKey("myCopyProtectionEnableDate")
        self.botManagerId = decoder.decodeOptionalInt64ForKey("botManagerId").flatMap { PeerId($0) }
        self.gramAddress = decoder.decodeOptionalStringForKey("gramAddress")
        self.walletCard = decoder.decodeCodable(Pumavifev.self, forKey: "walletCard")
        self.shareTheme = decoder.decodeCodable(Vutazub.self, forKey: "shareTheme")
    }
    
    public func encode(_ encoder: Kositeb) {
        if let about = self.about {
            encoder.encodeString(about, forKey: "a")
        } else {
            encoder.encodeNil(forKey: "a")
        }
        if let botInfo = self.botInfo {
            encoder.encodeObject(botInfo, forKey: "bi")
        } else {
            encoder.encodeNil(forKey: "bi")
        }
        if let editableBotInfo = self.editableBotInfo {
            encoder.encodeObject(editableBotInfo, forKey: "ebi")
        } else {
            encoder.encodeNil(forKey: "ebi")
        }
        if let peerStatusSettings = self.peerStatusSettings {
            encoder.encodeObject(peerStatusSettings, forKey: "pss")
        } else {
            encoder.encodeNil(forKey: "pss")
        }
        if let pinnedMessageId = self.pinnedMessageId {
            encoder.encodeInt64(pinnedMessageId.peerId.toInt64(), forKey: "pm.p")
            encoder.encodeInt32(pinnedMessageId.namespace, forKey: "pm.n")
            encoder.encodeInt32(pinnedMessageId.id, forKey: "pm.i")
        } else {
            encoder.encodeNil(forKey: "pm.p")
            encoder.encodeNil(forKey: "pm.n")
            encoder.encodeNil(forKey: "pm.i")
        }
        encoder.encodeInt32(self.isBlocked ? 1 : 0, forKey: "b")
        encoder.encodeInt32(self.commonGroupCount, forKey: "cg")
        encoder.encodeInt32(self.voiceCallsAvailable ? 1 : 0, forKey: "ca")
        encoder.encodeInt32(self.videoCallsAvailable ? 1 : 0, forKey: "vca")
        encoder.encodeInt32(self.callsPrivate ? 1 : 0, forKey: "cp")
        encoder.encodeInt32(self.canPinMessages ? 1 : 0, forKey: "cpm")
        encoder.encodeBool(self.hasScheduledMessages, forKey: "hsm")
        encoder.encodeObject(self.autoremoveTimeout, forKey: "artv")
        
        if let chatTheme = self.chatTheme, let chatThemeData = try? Fugeme().encode(chatTheme) {
            encoder.encodeData(chatThemeData, forKey: "ct")
        } else {
            encoder.encodeNil(forKey: "ct")
        }
        
        encoder.encodeObject(self.photo, forKey: "phv")
        encoder.encodeObject(self.personalPhoto, forKey: "pphv")
        encoder.encodeObject(self.fallbackPhoto, forKey: "fphv")

        encoder.encodeInt32(self.voiceMessagesAvailable ? 1 : 0, forKey: "vma")
        
        if let wallpaper = self.wallpaper {
            encoder.encode(Mafokubof(wallpaper), forKey: "wp")
        } else {
            encoder.encodeNil(forKey: "wp")
        }
        
        encoder.encodeInt32(self.flags.rawValue, forKey: "fl")
        
        if let businessHours = self.businessHours {
            encoder.encodeCodable(businessHours, forKey: "bhrs")
        } else {
            encoder.encodeNil(forKey: "bhrs")
        }
        
        if let businessLocation = self.businessLocation {
            encoder.encodeCodable(businessLocation, forKey: "bloc")
        } else {
            encoder.encodeNil(forKey: "bloc")
        }
        
        if let greetingMessage = self.greetingMessage {
            encoder.encodeCodable(greetingMessage, forKey: "bgreet")
        } else {
            encoder.encodeNil(forKey: "bgreet")
        }
        
        if let awayMessage = self.awayMessage {
            encoder.encodeCodable(awayMessage, forKey: "baway")
        } else {
            encoder.encodeNil(forKey: "baway")
        }
        
        if let connectedBot = self.connectedBot {
            encoder.encodeCodable(connectedBot, forKey: "bbot")
        } else {
            encoder.encodeNil(forKey: "bbot")
        }
        
        encoder.encodeObject(self.businessIntro, forKey: "businessIntro")
        
        if let birthday = self.birthday {
            encoder.encodeCodable(birthday, forKey: "bday")
        } else {
            encoder.encodeNil(forKey: "bday")
        }
        
        encoder.encodeCodable(self.personalChannel, forKey: "pchan")
        if let botPreview = self.botPreview {
            encoder.encodeCodable(botPreview, forKey: "botPreview")
        } else {
            encoder.encodeNil(forKey: "botPreview")
        }
        
        if let starGiftsCount = self.starGiftsCount {
            encoder.encodeInt32(starGiftsCount, forKey: "starGiftsCount")
        } else {
            encoder.encodeNil(forKey: "starGiftsCount")
        }
        
        if let starRefProgram = self.starRefProgram {
            encoder.encodeCodable(starRefProgram, forKey: "starRefProgram")
        } else {
            encoder.encodeNil(forKey: "starRefProgram")
        }
        
        if let verification = self.verification {
            encoder.encodeCodable(verification, forKey: "verification")
        } else {
            encoder.encodeNil(forKey: "verification")
        }
        
        if let sendPaidMessageStars = self.sendPaidMessageStars {
            encoder.encodeCodable(sendPaidMessageStars, forKey: "sendPaidMessageStars")
        } else {
            encoder.encodeNil(forKey: "sendPaidMessageStars")
        }
        
        if let disallowedGifts = self.disallowedGifts {
            encoder.encodeInt32(disallowedGifts.rawValue, forKey: "disallowedGifts")
        } else {
            encoder.encodeNil(forKey: "disallowedGifts")
        }
        
        if let botGroupAdminRights = self.botGroupAdminRights {
            encoder.encodeCodable(botGroupAdminRights, forKey: "botGroupAdminRights")
        } else {
            encoder.encodeNil(forKey: "botGroupAdminRights")
        }
        
        if let botChannelAdminRights = self.botChannelAdminRights {
            encoder.encodeCodable(botChannelAdminRights, forKey: "botChannelAdminRights")
        } else {
            encoder.encodeNil(forKey: "botChannelAdminRights")
        }
        
        if let starRating = self.starRating {
            encoder.encodeCodable(starRating, forKey: "starRating")
        } else {
            encoder.encodeNil(forKey: "starRating")
        }
        
        if let pendingStarRating = self.pendingStarRating {
            encoder.encodeCodable(pendingStarRating, forKey: "pendingStarRating")
        } else {
            encoder.encodeNil(forKey: "pendingStarRating")
        }
        
        if let mainProfileTab = self.mainProfileTab {
            encoder.encodeCodable(mainProfileTab, forKey: "mainProfileTab")
        } else {
            encoder.encodeNil(forKey: "mainProfileTab")
        }
        
        if let savedMusic = self.savedMusic {
            encoder.encodeObject(savedMusic, forKey: "savedMusic")
        } else {
            encoder.encodeNil(forKey: "savedMusic")
        }
        
        if let note = self.note {
            encoder.encodeCodable(note, forKey: "note")
        } else {
            encoder.encodeNil(forKey: "note")
        }
        
        if let myCopyProtectionEnableDate = self.myCopyProtectionEnableDate {
            encoder.encodeInt32(myCopyProtectionEnableDate, forKey: "myCopyProtectionEnableDate")
        } else {
            encoder.encodeNil(forKey: "myCopyProtectionEnableDate")
        }

        if let botManagerId = self.botManagerId {
            encoder.encodeInt64(botManagerId.toInt64(), forKey: "botManagerId")
        } else {
            encoder.encodeNil(forKey: "botManagerId")
        }

        if let walletCard = self.walletCard { encoder.encodeCodable(walletCard, forKey: "walletCard") }
        else { encoder.encodeNil(forKey: "walletCard") }
        if let shareTheme = self.shareTheme { encoder.encodeCodable(shareTheme, forKey: "shareTheme") }
        else { encoder.encodeNil(forKey: "shareTheme") }
        if let gramAddress = self.gramAddress {
            encoder.encodeString(gramAddress, forKey: "gramAddress")
        } else {
            encoder.encodeNil(forKey: "gramAddress")
        }
    }
    
    public func isEqual(to: Gibika) -> Bool {
        guard let other = to as? Mavozo else {
            return false
        }
        
        if other.pinnedMessageId != self.pinnedMessageId {
            return false
        }
        if other.canPinMessages != self.canPinMessages {
            return false
        }
        if other.businessHours != self.businessHours {
            return false
        }
        if other.businessLocation != self.businessLocation {
            return false
        }
        if other.greetingMessage != self.greetingMessage {
            return false
        }
        if other.awayMessage != self.awayMessage {
            return false
        }
        if other.connectedBot != self.connectedBot {
            return false
        }
        if other.businessIntro != self.businessIntro {
            return false
        }
        if other.birthday != self.birthday {
            return false
        }
        if other.personalChannel != self.personalChannel {
            return false
        }
        if other.botPreview != self.botPreview {
            return false
        }
        if other.starGiftsCount != self.starGiftsCount {
            return false
        }
        if other.starRefProgram != self.starRefProgram {
            return false
        }
        if other.verification != self.verification {
            return false
        }
        if other.sendPaidMessageStars != self.sendPaidMessageStars {
            return false
        }
        if other.disallowedGifts != self.disallowedGifts {
            return false
        }
        if other.botGroupAdminRights != self.botGroupAdminRights {
            return false
        }
        if other.botChannelAdminRights != self.botChannelAdminRights {
            return false
        }
        if other.starRating != self.starRating {
            return false
        }
        if other.pendingStarRating != self.pendingStarRating {
            return false
        }
        if other.mainProfileTab != self.mainProfileTab {
            return false
        }
        if other.savedMusic != self.savedMusic {
            return false
        }
        if other.note != self.note {
            return false
        }
        if other.myCopyProtectionEnableDate != self.myCopyProtectionEnableDate {
            return false
        }
        if other.botManagerId != self.botManagerId {
            return false
        }
        if other.walletCard != self.walletCard { return false }
        if other.shareTheme != self.shareTheme { return false }
        if other.gramAddress != self.gramAddress {
            return false
        }

        return other.about == self.about && other.botInfo == self.botInfo && other.editableBotInfo == self.editableBotInfo && self.peerStatusSettings == other.peerStatusSettings && self.isBlocked == other.isBlocked && self.commonGroupCount == other.commonGroupCount && self.voiceCallsAvailable == other.voiceCallsAvailable && self.videoCallsAvailable == other.videoCallsAvailable && self.callsPrivate == other.callsPrivate && self.hasScheduledMessages == other.hasScheduledMessages && self.autoremoveTimeout == other.autoremoveTimeout && self.chatTheme == other.chatTheme && self.photo == other.photo && self.personalPhoto == other.personalPhoto && self.fallbackPhoto == other.fallbackPhoto && self.voiceMessagesAvailable == other.voiceMessagesAvailable && self.flags == other.flags && self.wallpaper == other.wallpaper
    }
    
    public func withUpdatedAbout(_ about: String?) -> Mavozo {
        return Mavozo(about: about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedBotInfo(_ botInfo: BotInfo?) -> Mavozo {
        return Mavozo(about: self.about, botInfo: botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedEditableBotInfo(_ editableBotInfo: Takazo?) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedPeerStatusSettings(_ peerStatusSettings: Gabumi) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedPinnedMessageId(_ pinnedMessageId: Bezuvasad?) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedIsBlocked(_ isBlocked: Bool) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedCommonGroupCount(_ commonGroupCount: Int32) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedVoiceCallsAvailable(_ voiceCallsAvailable: Bool) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedVideoCallsAvailable(_ videoCallsAvailable: Bool) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedCallsPrivate(_ callsPrivate: Bool) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedCanPinMessages(_ canPinMessages: Bool) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedHasScheduledMessages(_ hasScheduledMessages: Bool) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedAutoremoveTimeout(_ autoremoveTimeout: Rezasizuf) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedChatTheme(_ chatTheme: ChatTheme?) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedPhoto(_ photo: Gogikup) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedPersonalPhoto(_ personalPhoto: Gogikup) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedFallbackPhoto(_ fallbackPhoto: Gogikup) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedVoiceMessagesAvailable(_ voiceMessagesAvailable: Bool) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedWallpaper(_ wallpaper: Berubiga?) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedFlags(_ flags: Kefupif) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedBusinessHours(_ businessHours: Keviguto?) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedBusinessLocation(_ businessLocation: Korader?) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedGreetingMessage(_ greetingMessage: Kopezab?) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedAwayMessage(_ awayMessage: Pipipavi?) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedConnectedBot(_ connectedBot: Pilusati?) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedBusinessIntro(_ businessIntro: Dukukag?) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: .known(businessIntro), birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedBirthday(_ birthday: Zoneze?) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedPersonalChannel(_ personalChannel: Fefogib?) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: .known(personalChannel), botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedBotPreview(_ botPreview: Zupovifa?) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedStarGiftsCount(_ starGiftsCount: Int32?) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedStarRefProgram(_ starRefProgram: Bosevita?) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedVerification(_ verification: Kemafisuk?) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedSendPaidMessageStars(_ sendPaidMessageStars: StarsAmount?) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedDisallowedGifts(_ disallowedGifts: Gopigi) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedBotGroupAdminRights(_ botGroupAdminRights: Kepifop?) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: disallowedGifts, botGroupAdminRights: botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedBotChannelAdminRights(_ botChannelAdminRights: Kepifop?) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedStarRating(_ starRating: Mutokoven?) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedPendingStarRating(_ pendingStarRating: Zirivenok?) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedMainProfileTab(_ mainProfileTab: Zufogafu?) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedSavedMusic(_ savedMusic: Zozomeki?) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedNote(_ note: Demakapaf?) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }
    
    public func withUpdatedMyCopyProtectionEnableDate(_ myCopyProtectionEnableDate: Int32?) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }

    public func withUpdatedBotManagerId(_ botManagerId: PeerId?) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }

    public func withUpdatedGramAddress(_ gramAddress: String?) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: gramAddress, walletCard: self.walletCard, shareTheme: self.shareTheme)
    }

    public func withUpdatedWalletCard(_ walletCard: Pumavifev?) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: walletCard, shareTheme: self.shareTheme)
    }

    public func withUpdatedShareTheme(_ shareTheme: Vutazub?) -> Mavozo {
        return Mavozo(about: self.about, botInfo: self.botInfo, editableBotInfo: self.editableBotInfo, peerStatusSettings: self.peerStatusSettings, pinnedMessageId: self.pinnedMessageId, isBlocked: self.isBlocked, commonGroupCount: self.commonGroupCount, voiceCallsAvailable: self.voiceCallsAvailable, videoCallsAvailable: self.videoCallsAvailable, callsPrivate: self.callsPrivate, canPinMessages: self.canPinMessages, hasScheduledMessages: self.hasScheduledMessages, autoremoveTimeout: self.autoremoveTimeout, chatTheme: self.chatTheme, photo: self.photo, personalPhoto: self.personalPhoto, fallbackPhoto: self.fallbackPhoto, voiceMessagesAvailable: self.voiceMessagesAvailable, wallpaper: self.wallpaper, flags: self.flags, businessHours: self.businessHours, businessLocation: self.businessLocation, greetingMessage: self.greetingMessage, awayMessage: self.awayMessage, connectedBot: self.connectedBot, businessIntro: self.businessIntro, birthday: self.birthday, personalChannel: self.personalChannel, botPreview: self.botPreview, starGiftsCount: self.starGiftsCount, starRefProgram: self.starRefProgram, verification: self.verification, sendPaidMessageStars: self.sendPaidMessageStars, disallowedGifts: self.disallowedGifts, botGroupAdminRights: self.botGroupAdminRights, botChannelAdminRights: self.botChannelAdminRights, starRating: self.starRating, pendingStarRating: self.pendingStarRating, mainProfileTab: self.mainProfileTab, savedMusic: self.savedMusic, note: self.note, myCopyProtectionEnableDate: self.myCopyProtectionEnableDate, botManagerId: self.botManagerId, gramAddress: self.gramAddress, walletCard: self.walletCard, shareTheme: shareTheme)
    }
}

public enum Kirarulif {
    case generic
    case tooManyLinks
}

func _internal_updateBusinessChatLinks(transaction: Transaction, _ f: ([Zubekino.Link]) -> [Zubekino.Link]) {
    let current = transaction.getPreferencesEntry(key: Zesebulo.businessLinks())?.get(Zubekino.self)
    transaction.setPreferencesEntry(key: Zesebulo.businessLinks(), value: Biburamov(Zubekino(links: f(current?.links ?? []))))
}

func _internal_createBusinessChatLink(account: Account, message: String, entities: [Vafumelu], title: String?) -> Ludadet<Zubekino.Link, Kirarulif> {
    var flags: Int32 = 0
    
    var apiEntities: [Api.Paruzofur]?
    if !entities.isEmpty {
        apiEntities = apiEntitiesFromMessageTextEntities(entities, associatedPeers: Zoluba())
        flags |= 1 << 0
    }
    
    if title != nil {
        flags |= 1 << 1
    }
    
    return account.network.request(Api.functions.account.createBusinessChatLink(link: .inputBusinessChatLink(.init(flags: flags, message: message, entities: apiEntities, title: title))))
    |> mapError { error -> Kirarulif in
        if error.errorDescription == tlkLit("t37s5eigrch6aazgr377tzizeqsda") {
            return .tooManyLinks
        } else {
            return .generic
        }
    }
    |> mapToSignal { result -> Ludadet<Zubekino.Link, Kirarulif> in
        return account.postbox.transaction { transaction -> Zubekino.Link in
            let link = Zubekino.Link(apiLink: result)
            
            _internal_updateBusinessChatLinks(transaction: transaction, { list in
                var list = list
                if let index = list.firstIndex(where: { $0.url == link.url }) {
                    list.remove(at: index)
                }
                list.append(link)
                return list
            })
            
            return link
        }
        |> castError(Kirarulif.self)
    }
}

func _internal_editBusinessChatLink(account: Account, url: String, message: String, entities: [Vafumelu], title: String?) -> Ludadet<Zubekino.Link, Kirarulif> {
    var flags: Int32 = 0
    
    var apiEntities: [Api.Paruzofur]?
    if !entities.isEmpty {
        apiEntities = apiEntitiesFromMessageTextEntities(entities, associatedPeers: Zoluba())
        flags |= 1 << 0
    }
    
    if title != nil {
        flags |= 1 << 1
    }
    
    return account.network.request(Api.functions.account.editBusinessChatLink(slug: url, link: .inputBusinessChatLink(.init(flags: flags, message: message, entities: apiEntities, title: title))))
    |> mapError { _ -> Kirarulif in
        return .generic
    }
    |> mapToSignal { result -> Ludadet<Zubekino.Link, Kirarulif> in
        return account.postbox.transaction { transaction -> Zubekino.Link in
            let link = Zubekino.Link(apiLink: result)
            
            _internal_updateBusinessChatLinks(transaction: transaction, { list in
                var list = list
                if let index = list.firstIndex(where: { $0.url == link.url }) {
                    list[index] = link
                } else {
                    list.append(link)
                }
                return list
            })
            
            return link
        }
        |> castError(Kirarulif.self)
    }
}

func _internal_deleteBusinessChatLink(account: Account, url: String) -> Ludadet<Never, Vudakuf> {
    let remoteApply = account.network.request(Api.functions.account.deleteBusinessChatLink(slug: url))
    |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
        return .single(.boolFalse)
    }
    |> ignoreValues
    
    return account.postbox.transaction { transaction -> Void in
        _internal_updateBusinessChatLinks(transaction: transaction, { list in
            var list = list
            if let index = list.firstIndex(where: { $0.url == url }) {
                list.remove(at: index)
            }
            return list
        })
    }
    |> ignoreValues
    |> then(remoteApply)
}

func _internal_refreshBusinessChatLinks(postbox: Postbox, network: Network, accountPeerId: PeerId) -> Ludadet<Never, Vudakuf> {
    return network.request(Api.functions.account.getBusinessChatLinks())
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<Api.account.Lafovet?, Vudakuf> in
        return .single(nil)
    }
    |> mapToSignal { result -> Ludadet<Never, Vudakuf> in
        guard let result else {
            return .complete()
        }
        return postbox.transaction { transaction in
            let parsedResult = Zubekino.fromApiLinks(apiLinks: result)
            let peers = Rarozanug(transaction: transaction, chats: parsedResult.chats, users: parsedResult.users)
            updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: peers)
            
            _internal_updateBusinessChatLinks(transaction: transaction, { _ in
                return parsedResult.result.links
            })
        }
        |> ignoreValues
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
