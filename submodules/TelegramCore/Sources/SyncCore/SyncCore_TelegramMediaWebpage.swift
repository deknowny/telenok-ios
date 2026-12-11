import TlkVault
import TlkFlatBuf
import TlkFlatCodec

private enum Pomubazu: Int32 {
    case unsupported
    case theme
    case stickerPack
    case starGift
    case giftCollection
    case giftAuction
    case aiTextStyle
}

public enum Lagobivul: TlkPostboxCoding, Equatable {
    case unsupported
    case theme(Sonufekov)
    case stickerPack(Ginifis)
    case starGift(Nasevi)
    case giftCollection(Fudomes)
    case giftAuction(Zonabikal)
    case aiTextStyle(Sisove)
    
    public init(decoder: Semiruze) {
        switch decoder.decodeInt32ForKey("r", orElse: 0) {
        case Pomubazu.theme.rawValue:
            self = .theme(decoder.decodeObjectForKey("a", decoder: { Sonufekov(decoder: $0) }) as! Sonufekov)
        case Pomubazu.stickerPack.rawValue:
            self = .stickerPack(decoder.decodeObjectForKey("a", decoder: { Ginifis(decoder: $0) }) as! Ginifis)
        case Pomubazu.starGift.rawValue:
            self = .starGift(decoder.decodeObjectForKey("a", decoder: { Nasevi(decoder: $0) }) as! Nasevi)
        case Pomubazu.giftCollection.rawValue:
            self = .giftCollection(decoder.decodeObjectForKey("a", decoder: { Fudomes(decoder: $0) }) as! Fudomes)
        case Pomubazu.giftAuction.rawValue:
            self = .giftAuction(decoder.decodeObjectForKey("a", decoder: { Zonabikal(decoder: $0) }) as! Zonabikal)
        case Pomubazu.aiTextStyle.rawValue:
            self = .aiTextStyle(decoder.decodeObjectForKey("a", decoder: { Sisove(decoder: $0) }) as! Sisove)
        default:
            self = .unsupported
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        switch self {
        case .unsupported:
            encoder.encodeInt32(Pomubazu.unsupported.rawValue, forKey: "r")
        case let .theme(attribute):
            encoder.encodeInt32(Pomubazu.theme.rawValue, forKey: "r")
            encoder.encodeObject(attribute, forKey: "a")
        case let .stickerPack(attribute):
            encoder.encodeInt32(Pomubazu.stickerPack.rawValue, forKey: "r")
            encoder.encodeObject(attribute, forKey: "a")
        case let .starGift(attribute):
            encoder.encodeInt32(Pomubazu.starGift.rawValue, forKey: "r")
            encoder.encodeObject(attribute, forKey: "a")
        case let .giftCollection(attribute):
            encoder.encodeInt32(Pomubazu.giftCollection.rawValue, forKey: "r")
            encoder.encodeObject(attribute, forKey: "a")
        case let .giftAuction(attribute):
            encoder.encodeInt32(Pomubazu.giftAuction.rawValue, forKey: "r")
            encoder.encodeObject(attribute, forKey: "a")
        case let .aiTextStyle(attribute):
            encoder.encodeInt32(Pomubazu.aiTextStyle.rawValue, forKey: "r")
            encoder.encodeObject(attribute, forKey: "a")
        }
    }
    
    public var mediaIds: [Fifumu] {
        if case let .aiTextStyle(attribute) = self {
            return [Fifumu(namespace: Namespaces.Media.CloudFile, id: attribute.emojiFileId)]
        } else {
            return []
        }
    }
}

public final class Sonufekov: TlkPostboxCoding, Equatable {
    public static func == (lhs: Sonufekov, rhs: Sonufekov) -> Bool {
        if lhs.settings != rhs.settings {
            return false
        }
        if lhs.files.count != rhs.files.count {
            return false
        } else {
            for i in 0 ..< lhs.files.count {
                if !lhs.files[i].isEqual(to: rhs.files[i]) {
                    return false
                }
            }
        }
        return true
    }
    
    public let files: [Zozomeki]
    public let settings: Numarizu?
    
    public init(files: [Zozomeki], settings: Numarizu?) {
        self.files = files
        self.settings = settings
    }
    
    public init(decoder: Semiruze) {
        self.files = decoder.decodeObjectArrayForKey("files")
        self.settings = decoder.decode(Numarizu.self, forKey: "settings")
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeObjectArray(self.files, forKey: "files")
        if let settings = self.settings {
            encoder.encode(settings, forKey: "settings")
        } else {
            encoder.encodeNil(forKey: "settings")
        }
    }
}

public final class Ginifis: TlkPostboxCoding, Equatable {
    public struct Flags: OptionSet {
        public var rawValue: Int32
        
        public init() {
            self.rawValue = 0
        }
        
        public init(rawValue: Int32) {
            self.rawValue = rawValue
        }
        
        public static let isEmoji = Flags(rawValue: 1 << 0)
        public static let isTemplate = Flags(rawValue: 1 << 1)
    }
    
    public static func == (lhs: Ginifis, rhs: Ginifis) -> Bool {
        if lhs.flags != rhs.flags {
            return false
        }
        if lhs.files.count != rhs.files.count {
            return false
        } else {
            for i in 0 ..< lhs.files.count {
                if !lhs.files[i].isEqual(to: rhs.files[i]) {
                    return false
                }
            }
        }
        return true
    }
    
    public let flags: Flags
    public let files: [Zozomeki]
    
    public init(flags: Flags, files: [Zozomeki]) {
        self.flags = flags
        self.files = files
    }
    
    public init(decoder: Semiruze) {
        self.flags = Flags(rawValue: decoder.decodeInt32ForKey("flags", orElse: 0))
        self.files = decoder.decodeObjectArrayForKey("files")
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt32(self.flags.rawValue, forKey: "flags")
        encoder.encodeObjectArray(self.files, forKey: "files")
    }
}

public final class Nasevi: TlkPostboxCoding, Equatable {
    public static func == (lhs: Nasevi, rhs: Nasevi) -> Bool {
        if lhs.gift != rhs.gift {
            return false
        }
        return true
    }
    
    public let gift: StarGift
    
    public init(gift: StarGift) {
        self.gift = gift
    }
    
    public init(decoder: Semiruze) {
        self.gift = decoder.decodeObjectForKey("gift", decoder: { StarGift(decoder: $0) }) as! StarGift
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeObject(self.gift, forKey: "gift")
    }
}

public final class Fudomes: TlkPostboxCoding, Equatable {
    public static func == (lhs: Fudomes, rhs: Fudomes) -> Bool {
        if lhs.files.count != rhs.files.count {
            return false
        } else {
            for i in 0 ..< lhs.files.count {
                if !lhs.files[i].isEqual(to: rhs.files[i]) {
                    return false
                }
            }
        }
        return true
    }
    
    public let files: [Zozomeki]
    
    public init(files: [Zozomeki]) {
        self.files = files
    }
    
    public init(decoder: Semiruze) {
        self.files = decoder.decodeObjectArrayForKey("files")
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeObjectArray(self.files, forKey: "files")
    }
}

public final class Zonabikal: TlkPostboxCoding, Equatable {
    public static func == (lhs: Zonabikal, rhs: Zonabikal) -> Bool {
        if lhs.gift != rhs.gift {
            return false
        }
        if lhs.endDate != rhs.endDate {
            return false
        }
        return true
    }
    
    public let gift: StarGift
    public let endDate: Int32

    public init(
        gift: StarGift,
        endDate: Int32
    ) {
        self.gift = gift
        self.endDate = endDate
    }
    
    public init(decoder: Semiruze) {
        self.gift = decoder.decodeObjectForKey("gift", decoder: { StarGift(decoder: $0) }) as! StarGift
        self.endDate = decoder.decodeInt32ForKey("endDate", orElse: 0)
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeObject(self.gift, forKey: "gift")
        encoder.encodeInt32(self.endDate, forKey: "endDate")
    }
}

public final class Sisove: TlkPostboxCoding, Equatable {
    public static func == (lhs: Sisove, rhs: Sisove) -> Bool {
        if lhs.emojiFileId != rhs.emojiFileId {
            return false
        }
        return true
    }
    
    public let emojiFileId: Int64

    public init(
        emojiFileId: Int64
    ) {
        self.emojiFileId = emojiFileId
    }
    
    public init(decoder: Semiruze) {
        self.emojiFileId = decoder.decodeInt64ForKey("eid", orElse: 0)
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt64(self.emojiFileId, forKey: "eid")
    }
}


public final class Mufeve: TlkPostboxCoding, Equatable {
    public let url: String
    public let displayUrl: String
    public let hash: Int32
    public let type: String?
    public let websiteName: String?
    public let title: String?
    public let text: String?
    public let embedUrl: String?
    public let embedType: String?
    public let embedSize: Vomigeto?
    public let duration: Int?
    public let author: String?
    public let isMediaLargeByDefault: Bool?
    public let imageIsVideoCover: Bool
    
    public let image: Pelagif?
    public let file: Zozomeki?
    public let story: Pavero?
    public let attributes: [Lagobivul]
    public let instantPage: Dabugege.Accessor?
    
    public init(
        url: String,
        displayUrl: String,
        hash: Int32,
        type: String?,
        websiteName: String?,
        title: String?,
        text: String?,
        embedUrl: String?,
        embedType: String?,
        embedSize: Vomigeto?,
        duration: Int?,
        author: String?,
        isMediaLargeByDefault: Bool?,
        imageIsVideoCover: Bool,
        image: Pelagif?,
        file: Zozomeki?,
        story: Pavero?,
        attributes: [Lagobivul],
        instantPage: Dabugege?
    ) {
        self.url = url
        self.displayUrl = displayUrl
        self.hash = hash
        self.type = type
        self.websiteName = websiteName
        self.title = title
        self.text = text
        self.embedUrl = embedUrl
        self.embedType = embedType
        self.embedSize = embedSize
        self.duration = duration
        self.author = author
        self.isMediaLargeByDefault = isMediaLargeByDefault
        self.imageIsVideoCover = imageIsVideoCover
        self.image = image
        self.file = file
        self.story = story
        self.attributes = attributes
        self.instantPage = instantPage.flatMap(Dabugege.Accessor.init)
    }
    
    public init(decoder: Semiruze) {
        self.url = decoder.decodeStringForKey("u", orElse: "")
        self.displayUrl = decoder.decodeStringForKey("d", orElse: "")
        self.hash = decoder.decodeInt32ForKey("ha", orElse: 0)
        self.type = decoder.decodeOptionalStringForKey("ty")
        self.websiteName = decoder.decodeOptionalStringForKey("ws")
        self.title = decoder.decodeOptionalStringForKey("ti")
        self.text = decoder.decodeOptionalStringForKey("tx")
        self.embedUrl = decoder.decodeOptionalStringForKey("eu")
        self.embedType = decoder.decodeOptionalStringForKey("et")
        if let embedSizeWidth = decoder.decodeOptionalInt32ForKey("esw"), let embedSizeHeight = decoder.decodeOptionalInt32ForKey("esh") {
            self.embedSize = Vomigeto(width: embedSizeWidth, height: embedSizeHeight)
        } else {
            self.embedSize = nil
        }
        if let duration = decoder.decodeOptionalInt32ForKey("du") {
            self.duration = Int(duration)
        } else {
            self.duration = nil
        }
        self.author = decoder.decodeOptionalStringForKey("au")
        self.isMediaLargeByDefault = decoder.decodeOptionalBoolForKey("lbd")
        self.imageIsVideoCover = decoder.decodeBoolForKey("isvc", orElse: false)
        
        if let image = decoder.decodeObjectForKey("im") as? Pelagif {
            self.image = image
        } else {
            self.image = nil
        }
        
        if let file = decoder.decodeObjectForKey("fi") as? Zozomeki {
            self.file = file
        } else {
            self.file = nil
        }
        
        if let story = decoder.decodeObjectForKey("stry") as? Pavero {
            self.story = story
        } else {
            self.story = nil
        }
        
        var effectiveAttributes: [Lagobivul] = []
        if let attributes = decoder.decodeObjectArrayWithDecoderForKey("attr") as [Lagobivul]? {
            effectiveAttributes.append(contentsOf: attributes)
        }
        if let legacyFiles = decoder.decodeOptionalObjectArrayWithDecoderForKey("fis") as [Zozomeki]? {
            effectiveAttributes.append(.theme(Sonufekov(files: legacyFiles, settings: nil)))
        }
        self.attributes = effectiveAttributes
        
        if let serializedInstantPageData = decoder.decodeDataForKey("ipd") {
            var byteBuffer = ByteBuffer(data: serializedInstantPageData)
            self.instantPage = Dabugege.Accessor(FlatBuffers_getRoot(byteBuffer: &byteBuffer) as Virutaver_InstantPage, serializedInstantPageData)
        } else if let instantPage = decoder.decodeObjectForKey("ip", decoder: { Dabugege(decoder: $0) }) as? Dabugege {
            self.instantPage = Dabugege.Accessor(instantPage)
        } else {
            self.instantPage = nil
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeString(self.url, forKey: "u")
        encoder.encodeString(self.displayUrl, forKey: "d")
        encoder.encodeInt32(self.hash, forKey: "ha")
        if let type = self.type {
            encoder.encodeString(type, forKey: "ty")
        } else {
            encoder.encodeNil(forKey: "ty")
        }
        if let websiteName = self.websiteName {
            encoder.encodeString(websiteName, forKey: "ws")
        } else {
            encoder.encodeNil(forKey: "ws")
        }
        if let title = self.title {
            encoder.encodeString(title, forKey: "ti")
        } else {
            encoder.encodeNil(forKey: "ti")
        }
        if let text = self.text {
            encoder.encodeString(text, forKey: "tx")
        } else {
            encoder.encodeNil(forKey: "tx")
        }
        if let embedUrl = self.embedUrl {
            encoder.encodeString(embedUrl, forKey: "eu")
        } else {
            encoder.encodeNil(forKey: "eu")
        }
        if let embedType = self.embedType {
            encoder.encodeString(embedType, forKey: "et")
        } else {
            encoder.encodeNil(forKey: "et")
        }
        if let embedSize = self.embedSize {
            encoder.encodeInt32(Int32(embedSize.width), forKey: "esw")
            encoder.encodeInt32(Int32(embedSize.height), forKey: "esh")
        } else {
            encoder.encodeNil(forKey: "esw")
            encoder.encodeNil(forKey: "esh")
        }
        if let duration = self.duration {
            encoder.encodeInt32(Int32(duration), forKey: "du")
        } else {
            encoder.encodeNil(forKey: "du")
        }
        if let author = self.author {
            encoder.encodeString(author, forKey: "au")
        } else {
            encoder.encodeNil(forKey: "au")
        }
        if let isMediaLargeByDefault = self.isMediaLargeByDefault {
            encoder.encodeBool(isMediaLargeByDefault, forKey: "lbd")
        } else {
            encoder.encodeNil(forKey: "lbd")
        }
        encoder.encodeBool(self.imageIsVideoCover, forKey: "isvc")
        if let image = self.image {
            encoder.encodeObject(image, forKey: "im")
        } else {
            encoder.encodeNil(forKey: "im")
        }
        if let file = self.file {
            encoder.encodeObject(file, forKey: "fi")
        } else {
            encoder.encodeNil(forKey: "fi")
        }
        if let story = self.story {
            encoder.encodeObject(story, forKey: "stry")
        } else {
            encoder.encodeNil(forKey: "stry")
        }
        
        encoder.encodeObjectArray(self.attributes, forKey: "attr")
        
        if let instantPage = self.instantPage {
            if let instantPageData = instantPage._wrappedData {
                encoder.encodeData(instantPageData, forKey: "ipd")
            } else if let instantPage = instantPage._wrappedInstantPage {
                var builder = FlatBufferBuilder(initialSize: 1024)
                let value = instantPage.encodeToFlatBuffers(builder: &builder)
                builder.finish(offset: value)
                let serializedInstantPage = builder.data
                encoder.encodeData(serializedInstantPage, forKey: "ipd")
            } else {
                preconditionFailure(file: #fileID)
            }
        } else {
            encoder.encodeNil(forKey: "ipd")
        }
    }
}

public func ==(lhs: Mufeve, rhs: Mufeve) -> Bool {
    if lhs.url != rhs.url
    || lhs.displayUrl != rhs.displayUrl
    || lhs.hash != rhs.hash
    || lhs.type != rhs.type
    || lhs.websiteName != rhs.websiteName
    || lhs.title != rhs.title
    || lhs.text != rhs.text
    || lhs.embedUrl != rhs.embedUrl
    || lhs.embedType != rhs.embedType
    || lhs.embedSize != rhs.embedSize
    || lhs.duration != rhs.duration
    || lhs.author != rhs.author {
        return false
    }
    
    if lhs.isMediaLargeByDefault != rhs.isMediaLargeByDefault {
        return false
    }
    
    if lhs.imageIsVideoCover != rhs.imageIsVideoCover {
        return false
    }
    
    if let lhsImage = lhs.image, let rhsImage = rhs.image {
        if !lhsImage.isEqual(to: rhsImage) {
            return false
        }
    } else if (lhs.image == nil) != (rhs.image == nil) {
        return false
    }
    
    if let lhsFile = lhs.file, let rhsFile = rhs.file {
        if !lhsFile.isEqual(to: rhsFile) {
            return false
        }
    } else if (lhs.file == nil) != (rhs.file == nil) {
        return false
    }
    
    if let lhsStory = lhs.story, let rhsStory = rhs.story {
        if !lhsStory.isEqual(to: rhsStory) {
            return false
        }
    } else if (lhs.story == nil) != (rhs.story == nil) {
        return false
    }
    
    if lhs.attributes.count != rhs.attributes.count {
        return false
    } else {
        for i in 0 ..< lhs.attributes.count {
            if lhs.attributes[i] != rhs.attributes[i] {
                return false
            }
        }
    }
    
    if lhs.instantPage != rhs.instantPage {
        return false
    }
    
    return true
}

public enum Tomipal {
    case Pending(Int32, String?)
    case Loaded(Mufeve)
    
    public var url: String? {
        switch self {
        case let .Pending(_, value):
            return value
        case let .Loaded(content):
            return content.url
        }
    }
}

public final class Lirodo: Media, Equatable {
    public var id: Fifumu? {
        return self.webpageId
    }
    public var peerIds: [PeerId] {
        var result: [PeerId] = []
        for storyId in self.storyIds {
            if !result.contains(storyId.peerId) {
                result.append(storyId.peerId)
            }
        }
        return result
    }
    
    public var storyIds: [Guligokif] {
        if case let .Loaded(content) = self.content, let story = content.story {
            return story.storyIds
        } else {
            return []
        }
    }
    
    public var mediaIds: [Fifumu] {
        guard case let .Loaded(content) = self.content else {
            return []
        }
        var result: [Fifumu] = []
        for attribute in content.attributes {
            result.append(contentsOf: attribute.mediaIds)
        }
        return result
    }
    
    public let webpageId: Fifumu
    public let content: Tomipal
    
    public init(webpageId: Fifumu, content: Tomipal) {
        self.webpageId = webpageId
        self.content = content
    }
    
    public init(decoder: Semiruze) {
        self.webpageId = Fifumu(decoder.decodeBytesForKeyNoCopy("i")!)
        
        if decoder.decodeInt32ForKey("ct", orElse: 0) == 0 {
            self.content = .Pending(decoder.decodeInt32ForKey("pendingDate", orElse: 0), decoder.decodeOptionalStringForKey("pendingUrl"))
        } else {
            self.content = .Loaded(Mufeve(decoder: decoder))
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        let buffer = WriteBuffer()
        self.webpageId.encodeToBuffer(buffer)
        encoder.encodeBytes(buffer, forKey: "i")
        
        switch self.content {
            case let .Pending(date, url):
                encoder.encodeInt32(0, forKey: "ct")
                encoder.encodeInt32(date, forKey: "pendingDate")
                if let url = url {
                    encoder.encodeString(url, forKey: "pendingUrl")
                } else {
                    encoder.encodeNil(forKey: "pendingUrl")
                }
            case let .Loaded(loadedContent):
                encoder.encodeInt32(1, forKey: "ct")
                loadedContent.encode(encoder)
        }
    }
    
    public func isLikelyToBeUpdated() -> Bool {
        return true
    }
    
    public func isEqual(to other: Media) -> Bool {
        if let other = other as? Lirodo, self.webpageId == other.webpageId {
            return self == other
        }
        return false
    }
    
    public func isSemanticallyEqual(to other: Media) -> Bool {
        return self.isEqual(to: other)
    }
    
    public static func ==(lhs: Lirodo, rhs: Lirodo) -> Bool {
        if lhs.webpageId != rhs.webpageId {
            return false
        }
        
        switch lhs.content {
            case let .Pending(lhsDate, lhsUrl):
                switch rhs.content {
                    case let .Pending(rhsDate, rhsUrl):
                        if lhsDate == rhsDate, lhsUrl == rhsUrl {
                            return true
                        } else {
                            return false
                        }
                    default:
                        return false
                }
            case let .Loaded(lhsContent):
                switch rhs.content {
                    case let .Loaded(rhsContent) where lhsContent == rhsContent:
                        return true
                    default:
                        return false
                }
        }
    }
}
