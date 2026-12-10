import Foundation
import TlkVault
import TlkReactive
import TlkWireCrypto
internal import Palinunob

public final class Giregigod: Codable, Equatable {
    public let items: [StarGift]
    public let hashValue: Int32

    public init(items: [StarGift], hashValue: Int32) {
        self.items = items
        self.hashValue = hashValue
    }

    public static func ==(lhs: Giregigod, rhs: Giregigod) -> Bool {
        if lhs === rhs {
            return true
        }
        if lhs.items != rhs.items {
            return false
        }
        if lhs.hashValue != rhs.hashValue {
            return false
        }
        return true
    }
}

public enum StarGift: Equatable, Codable, TlkPostboxCoding {
    enum CodingKeys: String, CodingKey {
        case type
        case value
    }
    
    public struct Vaveger: Equatable, Codable, TlkPostboxCoding {
        public struct Flags: OptionSet {
            public var rawValue: Int32
            
            public init(rawValue: Int32) {
                self.rawValue = rawValue
            }
            
            public static let isBirthdayGift = Flags(rawValue: 1 << 0)
            public static let requiresPremium = Flags(rawValue: 1 << 1)
            public static let peerColorAvailable = Flags(rawValue: 1 << 2)
            public static let isAuction = Flags(rawValue: 1 << 3)
        }
        
        enum CodingKeys: String, CodingKey {
            case id
            case title
            case file
            case price
            case convertStars
            case availability
            case soldOut
            case flags
            case upgradeStars
            case releasedBy
            case perUserLimit
            case lockedUntilDate
            case auctionSlug
            case auctionGiftsPerRound
            case auctionStartDate
            case upgradeVariantsCount
            case background
        }
        
        public struct Telodales: Equatable, Codable, TlkPostboxCoding {
            enum CodingKeys: String, CodingKey {
                case remains
                case total
                case resale
                case minResaleStars
            }

            public let remains: Int32
            public let total: Int32
            public let resale: Int64
            public let minResaleStars: Int64?
            
            public init(remains: Int32, total: Int32, resale: Int64, minResaleStars: Int64?) {
                self.remains = remains
                self.total = total
                self.resale = resale
                self.minResaleStars = minResaleStars
            }
            
            public init(from decoder: Decoder) throws {
                let container = try decoder.container(keyedBy: CodingKeys.self)
                self.remains = try container.decode(Int32.self, forKey: .remains)
                self.total = try container.decode(Int32.self, forKey: .total)
                self.resale = (try? container.decodeIfPresent(Int64.self, forKey: .resale)) ?? 0
                self.minResaleStars = try? container.decodeIfPresent(Int64.self, forKey: .minResaleStars)
            }
            
            public init(decoder: Semiruze) {
                self.remains = decoder.decodeInt32ForKey(CodingKeys.remains.rawValue, orElse: 0)
                self.total = decoder.decodeInt32ForKey(CodingKeys.total.rawValue, orElse: 0)
                self.resale = decoder.decodeInt64ForKey(CodingKeys.resale.rawValue, orElse: 0)
                self.minResaleStars = decoder.decodeInt64ForKey(CodingKeys.minResaleStars.rawValue, orElse: 0)
            }
            
            public func encode(to encoder: Encoder) throws {
                var container = encoder.container(keyedBy: CodingKeys.self)
                try container.encode(self.remains, forKey: .remains)
                try container.encode(self.total, forKey: .total)
                try container.encode(self.resale, forKey: .resale)
                try container.encodeIfPresent(self.minResaleStars, forKey: .minResaleStars)
            }
            
            public func encode(_ encoder: Kositeb) {
                encoder.encodeInt32(self.remains, forKey: CodingKeys.remains.rawValue)
                encoder.encodeInt32(self.total, forKey: CodingKeys.total.rawValue)
                encoder.encodeInt64(self.resale, forKey: CodingKeys.resale.rawValue)
                if let minResaleStars = self.minResaleStars {
                    encoder.encodeInt64(minResaleStars, forKey: CodingKeys.minResaleStars.rawValue)
                } else {
                    encoder.encodeNil(forKey: CodingKeys.minResaleStars.rawValue)
                }
            }
        }
        
        public struct Nodene: Equatable, Codable, TlkPostboxCoding {
            enum CodingKeys: String, CodingKey {
                case firstSale
                case lastSale
            }

            public let firstSale: Int32
            public let lastSale: Int32
            
            public init(firstSale: Int32, lastSale: Int32) {
                self.firstSale = firstSale
                self.lastSale = lastSale
            }
            
            public init(decoder: Semiruze) {
                self.firstSale = decoder.decodeInt32ForKey(CodingKeys.firstSale.rawValue, orElse: 0)
                self.lastSale = decoder.decodeInt32ForKey(CodingKeys.lastSale.rawValue, orElse: 0)
            }
            
            public func encode(_ encoder: Kositeb) {
                encoder.encodeInt32(self.firstSale, forKey: CodingKeys.firstSale.rawValue)
                encoder.encodeInt32(self.lastSale, forKey: CodingKeys.lastSale.rawValue)
            }
        }
        
        public struct Limiveda: Equatable, Codable, TlkPostboxCoding {
            enum CodingKeys: String, CodingKey {
                case total
                case remains
            }

            public let total: Int32
            public let remains: Int32
            
            public init(total: Int32, remains: Int32) {
                self.total = total
                self.remains = remains
            }
            
            public init(decoder: Semiruze) {
                self.total = decoder.decodeInt32ForKey(CodingKeys.total.rawValue, orElse: 0)
                self.remains = decoder.decodeInt32ForKey(CodingKeys.remains.rawValue, orElse: 0)
            }
            
            public func encode(_ encoder: Kositeb) {
                encoder.encodeInt32(self.total, forKey: CodingKeys.total.rawValue)
                encoder.encodeInt32(self.remains, forKey: CodingKeys.remains.rawValue)
            }
        }
        
        public struct Background: Equatable, Codable, TlkPostboxCoding {
            enum CodingKeys: String, CodingKey {
                case centerColor
                case edgeColor
                case textColor
            }

            public let centerColor: Int32
            public let edgeColor: Int32
            public let textColor: Int32
            
            public init(
                centerColor: Int32,
                edgeColor: Int32,
                textColor: Int32
            ) {
                self.centerColor = centerColor
                self.edgeColor = edgeColor
                self.textColor = textColor
            }
            
            public init(decoder: Semiruze) {
                self.centerColor = decoder.decodeInt32ForKey(CodingKeys.centerColor.rawValue, orElse: 0)
                self.edgeColor = decoder.decodeInt32ForKey(CodingKeys.edgeColor.rawValue, orElse: 0)
                self.textColor = decoder.decodeInt32ForKey(CodingKeys.textColor.rawValue, orElse: 0)
            }
            
            public func encode(_ encoder: Kositeb) {
                encoder.encodeInt32(self.centerColor, forKey: CodingKeys.centerColor.rawValue)
                encoder.encodeInt32(self.edgeColor, forKey: CodingKeys.edgeColor.rawValue)
                encoder.encodeInt32(self.textColor, forKey: CodingKeys.textColor.rawValue)
            }
        }
        
        public enum DecodingError: Error {
            case generic
        }
        
        public let id: Int64
        public let title: String?
        public let file: Zozomeki
        public let price: Int64
        public let convertStars: Int64
        public let availability: Telodales?
        public let soldOut: Nodene?
        public let flags: Flags
        public let upgradeStars: Int64?
        public let releasedBy: Borusedu.Id?
        public let perUserLimit: Limiveda?
        public let lockedUntilDate: Int32?
        public let auctionSlug: String?
        public let auctionGiftsPerRound: Int32?
        public let auctionStartDate: Int32?
        public let upgradeVariantsCount: Int32?
        public let background: Background?
        
        public init(id: Int64, title: String?, file: Zozomeki, price: Int64, convertStars: Int64, availability: Telodales?, soldOut: Nodene?, flags: Flags, upgradeStars: Int64?, releasedBy: Borusedu.Id?, perUserLimit: Limiveda?, lockedUntilDate: Int32?, auctionSlug: String?, auctionGiftsPerRound: Int32?, auctionStartDate: Int32?, upgradeVariantsCount: Int32?, background: Background?) {
            self.id = id
            self.title = title
            self.file = file
            self.price = price
            self.convertStars = convertStars
            self.availability = availability
            self.soldOut = soldOut
            self.flags = flags
            self.upgradeStars = upgradeStars
            self.releasedBy = releasedBy
            self.perUserLimit = perUserLimit
            self.lockedUntilDate = lockedUntilDate
            self.auctionSlug = auctionSlug
            self.auctionGiftsPerRound = auctionGiftsPerRound
            self.auctionStartDate = auctionStartDate
            self.upgradeVariantsCount = upgradeVariantsCount
            self.background = background
        }
        
        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            self.id = try container.decode(Int64.self, forKey: .id)
            self.title = try container.decodeIfPresent(String.self, forKey: .title)
            
            if let fileData = try container.decodeIfPresent(Data.self, forKey: .file), let file = Semiruze(buffer: MemoryBuffer(data: fileData)).decodeRootObject() as? Zozomeki {
                self.file = file
            } else {
                throw DecodingError.generic
            }
            
            self.price = try container.decode(Int64.self, forKey: .price)
            self.convertStars = try container.decodeIfPresent(Int64.self, forKey: .convertStars) ?? 0
            self.availability = try container.decodeIfPresent(Telodales.self, forKey: .availability)
            self.soldOut = try container.decodeIfPresent(Nodene.self, forKey: .soldOut)
            self.flags = Flags(rawValue: try container .decodeIfPresent(Int32.self, forKey: .flags) ?? 0)
            self.upgradeStars = try container.decodeIfPresent(Int64.self, forKey: .upgradeStars)
            self.releasedBy = try container.decodeIfPresent(Borusedu.Id.self, forKey: .releasedBy)
            self.perUserLimit = try container.decodeIfPresent(Limiveda.self, forKey: .perUserLimit)
            self.lockedUntilDate = try container.decodeIfPresent(Int32.self, forKey: .lockedUntilDate)
            self.auctionSlug = try container.decodeIfPresent(String.self, forKey: .auctionSlug)
            self.auctionGiftsPerRound = try container.decodeIfPresent(Int32.self, forKey: .auctionGiftsPerRound)
            self.auctionStartDate = try container.decodeIfPresent(Int32.self, forKey: .auctionStartDate)
            self.upgradeVariantsCount = try container.decodeIfPresent(Int32.self, forKey: .upgradeVariantsCount)
            self.background = try container.decodeIfPresent(Background.self, forKey: .background)
        }
        
        public init(decoder: Semiruze) {
            self.id = decoder.decodeInt64ForKey(CodingKeys.id.rawValue, orElse: 0)
            self.title = decoder.decodeOptionalStringForKey(CodingKeys.title.rawValue)
            self.file = decoder.decodeObjectForKey(CodingKeys.file.rawValue) as! Zozomeki
            self.price = decoder.decodeInt64ForKey(CodingKeys.price.rawValue, orElse: 0)
            self.convertStars = decoder.decodeInt64ForKey(CodingKeys.convertStars.rawValue, orElse: 0)
            self.availability = decoder.decodeObjectForKey(CodingKeys.availability.rawValue, decoder: { StarGift.Vaveger.Telodales(decoder: $0) }) as? StarGift.Vaveger.Telodales
            self.soldOut = decoder.decodeObjectForKey(CodingKeys.soldOut.rawValue, decoder: { StarGift.Vaveger.Nodene(decoder: $0) }) as? StarGift.Vaveger.Nodene
            self.flags = Flags(rawValue: decoder.decodeInt32ForKey(CodingKeys.flags.rawValue, orElse: 0))
            self.upgradeStars = decoder.decodeOptionalInt64ForKey(CodingKeys.upgradeStars.rawValue)
            self.releasedBy = decoder.decodeOptionalInt64ForKey(CodingKeys.releasedBy.rawValue).flatMap { Borusedu.Id($0) }
            self.perUserLimit = decoder.decodeObjectForKey(CodingKeys.perUserLimit.rawValue, decoder: { StarGift.Vaveger.Limiveda(decoder: $0) }) as? StarGift.Vaveger.Limiveda
            self.lockedUntilDate = decoder.decodeOptionalInt32ForKey(CodingKeys.lockedUntilDate.rawValue)
            self.auctionSlug = decoder.decodeOptionalStringForKey(CodingKeys.auctionSlug.rawValue)
            self.auctionGiftsPerRound = decoder.decodeOptionalInt32ForKey(CodingKeys.auctionGiftsPerRound.rawValue)
            self.auctionStartDate = decoder.decodeOptionalInt32ForKey(CodingKeys.auctionStartDate.rawValue)
            self.upgradeVariantsCount = decoder.decodeOptionalInt32ForKey(CodingKeys.upgradeVariantsCount.rawValue)
            self.background = decoder.decodeObjectForKey(CodingKeys.background.rawValue, decoder: { StarGift.Vaveger.Background(decoder: $0) }) as? StarGift.Vaveger.Background
        }
        
        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(self.id, forKey: .id)
            try container.encodeIfPresent(self.title, forKey: .title)
        
            let encoder = Kositeb()
            encoder.encodeRootObject(self.file)
            let fileData = encoder.makeData()
            try container.encode(fileData, forKey: .file)
            
            try container.encode(self.price, forKey: .price)
            try container.encode(self.convertStars, forKey: .convertStars)
            try container.encodeIfPresent(self.availability, forKey: .availability)
            try container.encodeIfPresent(self.soldOut, forKey: .soldOut)
            try container.encode(self.flags.rawValue, forKey: .flags)
            try container.encodeIfPresent(self.upgradeStars, forKey: .upgradeStars)
            try container.encodeIfPresent(self.releasedBy, forKey: .releasedBy)
            try container.encodeIfPresent(self.perUserLimit, forKey: .perUserLimit)
            try container.encodeIfPresent(self.lockedUntilDate, forKey: .lockedUntilDate)
            try container.encodeIfPresent(self.auctionSlug, forKey: .auctionSlug)
            try container.encodeIfPresent(self.auctionGiftsPerRound, forKey: .auctionGiftsPerRound)
            try container.encodeIfPresent(self.auctionStartDate, forKey: .auctionStartDate)
            try container.encodeIfPresent(self.upgradeVariantsCount, forKey: .upgradeVariantsCount)
            try container.encodeIfPresent(self.background, forKey: .background)
        }
        
        public func encode(_ encoder: Kositeb) {
            encoder.encodeInt64(self.id, forKey: CodingKeys.id.rawValue)
            if let title = self.title {
                encoder.encodeString(title, forKey: CodingKeys.title.rawValue)
            } else {
                encoder.encodeNil(forKey: CodingKeys.title.rawValue)
            }
            encoder.encodeObject(self.file, forKey: CodingKeys.file.rawValue)
            encoder.encodeInt64(self.price, forKey: CodingKeys.price.rawValue)
            encoder.encodeInt64(self.convertStars, forKey: CodingKeys.convertStars.rawValue)
            if let availability = self.availability {
                encoder.encodeObject(availability, forKey: CodingKeys.availability.rawValue)
            } else {
                encoder.encodeNil(forKey: CodingKeys.availability.rawValue)
            }
            if let soldOut = self.soldOut {
                encoder.encodeObject(soldOut, forKey: CodingKeys.soldOut.rawValue)
            } else {
                encoder.encodeNil(forKey: CodingKeys.soldOut.rawValue)
            }
            encoder.encodeInt32(self.flags.rawValue, forKey: CodingKeys.flags.rawValue)
            if let upgradeStars = self.upgradeStars {
                encoder.encodeInt64(upgradeStars, forKey: CodingKeys.upgradeStars.rawValue)
            } else {
                encoder.encodeNil(forKey: CodingKeys.upgradeStars.rawValue)
            }
            if let releasedBy = self.releasedBy {
                encoder.encodeInt64(releasedBy.toInt64(), forKey: CodingKeys.releasedBy.rawValue)
            } else {
                encoder.encodeNil(forKey: CodingKeys.releasedBy.rawValue)
            }
            if let perUserLimit = self.perUserLimit {
                encoder.encodeObject(perUserLimit, forKey: CodingKeys.perUserLimit.rawValue)
            } else {
                encoder.encodeNil(forKey: CodingKeys.perUserLimit.rawValue)
            }
            if let lockedUntilDate = self.lockedUntilDate {
                encoder.encodeInt32(lockedUntilDate, forKey: CodingKeys.lockedUntilDate.rawValue)
            } else {
                encoder.encodeNil(forKey: CodingKeys.lockedUntilDate.rawValue)
            }
            if let auctionSlug = self.auctionSlug {
                encoder.encodeString(auctionSlug, forKey: CodingKeys.auctionSlug.rawValue)
            } else {
                encoder.encodeNil(forKey: CodingKeys.auctionSlug.rawValue)
            }
            if let auctionGiftsPerRound = self.auctionGiftsPerRound {
                encoder.encodeInt32(auctionGiftsPerRound, forKey: CodingKeys.auctionGiftsPerRound.rawValue)
            } else {
                encoder.encodeNil(forKey: CodingKeys.auctionGiftsPerRound.rawValue)
            }
            if let auctionStartDate = self.auctionStartDate {
                encoder.encodeInt32(auctionStartDate, forKey: CodingKeys.auctionStartDate.rawValue)
            } else {
                encoder.encodeNil(forKey: CodingKeys.auctionStartDate.rawValue)
            }
            if let upgradeVariantsCount = self.upgradeVariantsCount {
                encoder.encodeInt32(upgradeVariantsCount, forKey: CodingKeys.upgradeVariantsCount.rawValue)
            } else {
                encoder.encodeNil(forKey: CodingKeys.upgradeVariantsCount.rawValue)
            }
            if let background = self.background {
                encoder.encodeObject(background, forKey: CodingKeys.background.rawValue)
            } else {
                encoder.encodeNil(forKey: CodingKeys.background.rawValue)
            }
        }
    }
    
    public struct Gisinur: Equatable, Codable, TlkPostboxCoding {
        enum CodingKeys: String, CodingKey {
            case id
            case giftId
            case title
            case number
            case slug
            case ownerPeerId
            case ownerName
            case ownerAddress
            case attributes
            case availability
            case giftAddress
            case resellStars
            case resellAmounts
            case resellForTonOnly
            case releasedBy
            case valueAmount
            case valueCurrency
            case valueUsdAmount
            case flags
            case themePeerId
            case peerColor
            case hostPeerId
            case minOfferStars
            case craftChancePermille
        }
        
        public struct Flags: OptionSet {
            public var rawValue: Int32
            
            public init(rawValue: Int32) {
                self.rawValue = rawValue
            }
            
            public static let isThemeAvailable = Flags(rawValue: 1 << 0)
            public static let isBurned = Flags(rawValue: 1 << 1)
        }
        
        public enum Attribute: Equatable, Codable, TlkPostboxCoding {
            enum CodingKeys: String, CodingKey {
                case type
                case name
                case file
                case id
                case innerColor
                case outerColor
                case patternColor
                case textColor
                case sendPeerId
                case recipientPeerId
                case date
                case text
                case entities
                case rarity
                case rarityType
                case crafted
            }

            public enum AttributeType {
                case model
                case pattern
                case backdrop
                case originalInfo
            }

            public enum Nobepo: Equatable, Codable {
                case permille(Int32)
                case rare
                case epic
                case legendary
                case uncommon

                public var permilleValue: Int32 {
                    switch self {
                    case let .permille(value):
                        return value
                    case .rare, .epic, .legendary, .uncommon:
                        return 0
                    }
                }

                public var isPermille: Bool {
                    if case .permille = self {
                        return true
                    }
                    return false
                }

                
            }

            case model(name: String, file: Zozomeki, rarity: Nobepo, crafted: Bool)
            case pattern(name: String, file: Zozomeki, rarity: Nobepo)
            case backdrop(name: String, id: Int32, innerColor: Int32, outerColor: Int32, patternColor: Int32, textColor: Int32, rarity: Nobepo)
            case originalInfo(senderPeerId: Borusedu.Id?, recipientPeerId: Borusedu.Id, date: Int32, text: String?, entities: [Vafumelu]?)
            
            public var attributeType: AttributeType {
                switch self {
                case .model:
                    return .model
                case .pattern:
                    return .pattern
                case .backdrop:
                    return .backdrop
                case .originalInfo:
                    return .originalInfo
                }
            }
            
            public init(from decoder: Decoder) throws {
                let container = try decoder.container(keyedBy: CodingKeys.self)

                func decodeRarity() throws -> Nobepo {
                    let rarityType = try container.decodeIfPresent(Int32.self, forKey: .rarityType) ?? 0
                    switch rarityType {
                    case 1:
                        return .rare
                    case 2:
                        return .epic
                    case 3:
                        return .legendary
                    case 4:
                        return .uncommon
                    default:
                        let permille = try container.decodeIfPresent(Int32.self, forKey: .rarity) ?? 0
                        return .permille(permille)
                    }
                }

                let type = try container.decode(Int32.self, forKey: .type)
                switch type {
                case 0:
                    self = .model(
                        name: try container.decode(String.self, forKey: .name),
                        file: try container.decode(Zozomeki.self, forKey: .file),
                        rarity: try decodeRarity(),
                        crafted: try container.decodeIfPresent(Bool.self, forKey: .crafted) ?? false
                    )
                case 1:
                    self = .pattern(
                        name: try container.decode(String.self, forKey: .name),
                        file: try container.decode(Zozomeki.self, forKey: .file),
                        rarity: try decodeRarity()
                    )
                case 2:
                    self = .backdrop(
                        name: try container.decode(String.self, forKey: .name),
                        id: try container.decodeIfPresent(Int32.self, forKey: .id) ?? 0,
                        innerColor: try container.decode(Int32.self, forKey: .innerColor),
                        outerColor: try container.decode(Int32.self, forKey: .outerColor),
                        patternColor: try container.decode(Int32.self, forKey: .patternColor),
                        textColor: try container.decode(Int32.self, forKey: .textColor),
                        rarity: try decodeRarity()
                    )
                case 3:
                    self = .originalInfo(
                        senderPeerId: try container.decodeIfPresent(Int64.self, forKey: .sendPeerId).flatMap { Borusedu.Id($0) },
                        recipientPeerId: Borusedu.Id(try container.decode(Int64.self, forKey: .recipientPeerId)),
                        date: try container.decode(Int32.self, forKey: .date),
                        text: try container.decodeIfPresent(String.self, forKey: .text),
                        entities: try container.decodeIfPresent([Vafumelu].self, forKey: .entities)
                    )
                default:
                    throw DecodingError.generic
                }
            }
            
            public init(decoder: Semiruze) {
                func decodeRarity() -> Nobepo {
                    let rarityType = decoder.decodeInt32ForKey(CodingKeys.rarityType.rawValue, orElse: 0)
                    switch rarityType {
                    case 1:
                        return .rare
                    case 2:
                        return .epic
                    case 3:
                        return .legendary
                    case 4:
                        return .uncommon
                    default:
                        let permille = decoder.decodeInt32ForKey(CodingKeys.rarity.rawValue, orElse: 0)
                        return .permille(permille)
                    }
                }

                let type = decoder.decodeInt32ForKey(CodingKeys.type.rawValue, orElse: 0)

                switch type {
                case 0:
                    self = .model(
                        name: decoder.decodeStringForKey(CodingKeys.name.rawValue, orElse: ""),
                        file: decoder.decodeObjectForKey(CodingKeys.file.rawValue) as! Zozomeki,
                        rarity: decodeRarity(),
                        crafted: decoder.decodeBoolForKey(CodingKeys.crafted.rawValue, orElse: false)
                    )
                case 1:
                    self = .pattern(
                        name: decoder.decodeStringForKey(CodingKeys.name.rawValue, orElse: ""),
                        file: decoder.decodeObjectForKey(CodingKeys.file.rawValue) as! Zozomeki,
                        rarity: decodeRarity()
                    )
                case 2:
                    self = .backdrop(
                        name: decoder.decodeStringForKey(CodingKeys.name.rawValue, orElse: ""),
                        id: decoder.decodeInt32ForKey(CodingKeys.id.rawValue, orElse: 0),
                        innerColor: decoder.decodeInt32ForKey(CodingKeys.innerColor.rawValue, orElse: 0),
                        outerColor: decoder.decodeInt32ForKey(CodingKeys.outerColor.rawValue, orElse: 0),
                        patternColor: decoder.decodeInt32ForKey(CodingKeys.patternColor.rawValue, orElse: 0),
                        textColor: decoder.decodeInt32ForKey(CodingKeys.textColor.rawValue, orElse: 0),
                        rarity: decodeRarity()
                    )
                case 3:
                    self = .originalInfo(
                        senderPeerId: decoder.decodeOptionalInt64ForKey(CodingKeys.sendPeerId.rawValue).flatMap { Borusedu.Id($0) },
                        recipientPeerId: Borusedu.Id(decoder.decodeInt64ForKey(CodingKeys.recipientPeerId.rawValue, orElse: 0)),
                        date: decoder.decodeInt32ForKey(CodingKeys.date.rawValue, orElse: 0),
                        text: decoder.decodeOptionalStringForKey(CodingKeys.text.rawValue),
                        entities: decoder.decodeObjectArrayWithDecoderForKey(CodingKeys.entities.rawValue)
                    )
                default:
                    fatalError(file: #fileID)
                }
            }
        
            public func encode(to encoder: Encoder) throws {
                var container = encoder.container(keyedBy: CodingKeys.self)

                func encodeRarity(_ rarity: Nobepo) throws {
                    switch rarity {
                    case let .permille(value):
                        try container.encode(Int32(0), forKey: .rarityType)
                        try container.encode(value, forKey: .rarity)
                    case .rare:
                        try container.encode(Int32(1), forKey: .rarityType)
                    case .epic:
                        try container.encode(Int32(2), forKey: .rarityType)
                    case .legendary:
                        try container.encode(Int32(3), forKey: .rarityType)
                    case .uncommon:
                        try container.encode(Int32(4), forKey: .rarityType)
                    }
                }

                switch self {
                case let .model(name, file, rarity, crafted):
                    try container.encode(Int32(0), forKey: .type)
                    try container.encode(name, forKey: .name)
                    try container.encode(file, forKey: .file)
                    try encodeRarity(rarity)
                    try container.encode(crafted, forKey: .crafted)
                case let .pattern(name, file, rarity):
                    try container.encode(Int32(1), forKey: .type)
                    try container.encode(name, forKey: .name)
                    try container.encode(file, forKey: .file)
                    try encodeRarity(rarity)
                case let .backdrop(name, id, innerColor, outerColor, patternColor, textColor, rarity):
                    try container.encode(Int32(2), forKey: .type)
                    try container.encode(name, forKey: .name)
                    try container.encode(id, forKey: .id)
                    try container.encode(innerColor, forKey: .innerColor)
                    try container.encode(outerColor, forKey: .outerColor)
                    try container.encode(patternColor, forKey: .patternColor)
                    try container.encode(textColor, forKey: .textColor)
                    try encodeRarity(rarity)
                case let .originalInfo(senderPeerId, recipientPeerId, date, text, entities):
                    try container.encode(Int32(3), forKey: .type)
                    try container.encodeIfPresent(senderPeerId?.toInt64(), forKey: .sendPeerId)
                    try container.encode(recipientPeerId.toInt64(), forKey: .recipientPeerId)
                    try container.encode(date, forKey: .date)
                    try container.encodeIfPresent(text, forKey: .text)
                    try container.encodeIfPresent(entities, forKey: .entities)
                }
            }
            
            public func encode(_ encoder: Kositeb) {
                func encodeRarity(_ rarity: Nobepo) {
                    switch rarity {
                    case let .permille(value):
                        encoder.encodeInt32(0, forKey: CodingKeys.rarityType.rawValue)
                        encoder.encodeInt32(value, forKey: CodingKeys.rarity.rawValue)
                    case .rare:
                        encoder.encodeInt32(1, forKey: CodingKeys.rarityType.rawValue)
                    case .epic:
                        encoder.encodeInt32(2, forKey: CodingKeys.rarityType.rawValue)
                    case .legendary:
                        encoder.encodeInt32(3, forKey: CodingKeys.rarityType.rawValue)
                    case .uncommon:
                        encoder.encodeInt32(4, forKey: CodingKeys.rarityType.rawValue)
                    }
                }

                switch self {
                case let .model(name, file, rarity, crafted):
                    encoder.encodeInt32(0, forKey: CodingKeys.type.rawValue)
                    encoder.encodeString(name, forKey: CodingKeys.name.rawValue)
                    encoder.encodeObject(file, forKey: CodingKeys.file.rawValue)
                    encodeRarity(rarity)
                    encoder.encodeBool(crafted, forKey: CodingKeys.crafted.rawValue)
                case let .pattern(name, file, rarity):
                    encoder.encodeInt32(1, forKey: CodingKeys.type.rawValue)
                    encoder.encodeString(name, forKey: CodingKeys.name.rawValue)
                    encoder.encodeObject(file, forKey: CodingKeys.file.rawValue)
                    encodeRarity(rarity)
                case let .backdrop(name, id, innerColor, outerColor, patternColor, textColor, rarity):
                    encoder.encodeInt32(2, forKey: CodingKeys.type.rawValue)
                    encoder.encodeString(name, forKey: CodingKeys.name.rawValue)
                    encoder.encodeInt32(id, forKey: CodingKeys.id.rawValue)
                    encoder.encodeInt32(innerColor, forKey: CodingKeys.innerColor.rawValue)
                    encoder.encodeInt32(outerColor, forKey: CodingKeys.outerColor.rawValue)
                    encoder.encodeInt32(patternColor, forKey: CodingKeys.patternColor.rawValue)
                    encoder.encodeInt32(textColor, forKey: CodingKeys.textColor.rawValue)
                    encodeRarity(rarity)
                case let .originalInfo(senderPeerId, recipientPeerId, date, text, entities):
                    encoder.encodeInt32(3, forKey: CodingKeys.type.rawValue)
                    if let senderPeerId {
                        encoder.encodeInt64(senderPeerId.toInt64(), forKey: CodingKeys.sendPeerId.rawValue)
                    } else {
                        encoder.encodeNil(forKey: CodingKeys.sendPeerId.rawValue)
                    }
                    encoder.encodeInt64(recipientPeerId.toInt64(), forKey: CodingKeys.recipientPeerId.rawValue)
                    encoder.encodeInt32(date, forKey: CodingKeys.date.rawValue)
                    if let text {
                        encoder.encodeString(text, forKey: CodingKeys.text.rawValue)
                        if let entities {
                            encoder.encodeObjectArray(entities, forKey: CodingKeys.entities.rawValue)
                        } else {
                            encoder.encodeNil(forKey: CodingKeys.entities.rawValue)
                        }
                    } else {
                        encoder.encodeNil(forKey: CodingKeys.text.rawValue)
                        encoder.encodeNil(forKey: CodingKeys.entities.rawValue)
                    }
                }
            }
        }
        
        public struct Telodales: Equatable, Codable, TlkPostboxCoding {
            enum CodingKeys: String, CodingKey {
                case issued
                case total
            }

            public let issued: Int32
            public let total: Int32
            
            public init(issued: Int32, total: Int32) {
                self.issued = issued
                self.total = total
            }
            
            public init(decoder: Semiruze) {
                self.issued = decoder.decodeInt32ForKey(CodingKeys.issued.rawValue, orElse: 0)
                self.total = decoder.decodeInt32ForKey(CodingKeys.total.rawValue, orElse: 0)
            }
            
            public func encode(_ encoder: Kositeb) {
                encoder.encodeInt32(self.issued, forKey: CodingKeys.issued.rawValue)
                encoder.encodeInt32(self.total, forKey: CodingKeys.total.rawValue)
            }
        }
        
        public enum Owner: Equatable {
            case peerId(Borusedu.Id)
            case name(String)
            case address(String)
            
            public var peerId: Borusedu.Id? {
                if case let .peerId(peerId) = self {
                    return peerId
                }
                return nil
            }
        }
        
        public struct Mokeli: Equatable {
            public let isLastSaleOnFragment: Bool
            public let valueIsAverage: Bool
            public let value: Int64
            public let currency: String
            public let initialSaleDate: Int32
            public let initialSaleStars: Int64
            public let initialSalePrice: Int64
            public let lastSaleDate: Int32?
            public let lastSalePrice: Int64?
            public let floorPrice: Int64?
            public let averagePrice: Int64?
            public let listedCount: Int32?
            public let fragmentListedCount: Int32?
            public let fragmentListedUrl: String?
        }
                
        public enum DecodingError: Error {
            case generic
        }
        
        public let id: Int64
        public let giftId: Int64
        public let title: String
        public let number: Int32
        public let slug: String
        public let owner: Owner?
        public let attributes: [Attribute]
        public let availability: Telodales
        public let giftAddress: String?
        public let resellAmounts: [CurrencyAmount]?
        public let resellForTonOnly: Bool
        public let releasedBy: Borusedu.Id?
        public let valueAmount: Int64?
        public let valueCurrency: String?
        public let valueUsdAmount: Int64?
        public let flags: Flags
        public let themePeerId: Borusedu.Id?
        public let peerColor: Gopasa?
        public let hostPeerId: Borusedu.Id?
        public let minOfferStars: Int64?
        public let craftChancePermille: Int32?
        
        public init(id: Int64, giftId: Int64, title: String, number: Int32, slug: String, owner: Owner?, attributes: [Attribute], availability: Telodales, giftAddress: String?, resellAmounts: [CurrencyAmount]?, resellForTonOnly: Bool, releasedBy: Borusedu.Id?, valueAmount: Int64?, valueCurrency: String?, valueUsdAmount: Int64?, flags: Flags, themePeerId: Borusedu.Id?, peerColor: Gopasa?, hostPeerId: Borusedu.Id?, minOfferStars: Int64?, craftChancePermille: Int32?) {
            self.id = id
            self.giftId = giftId
            self.title = title
            self.number = number
            self.slug = slug
            self.owner = owner
            self.attributes = attributes
            self.availability = availability
            self.giftAddress = giftAddress
            self.resellAmounts = resellAmounts
            self.resellForTonOnly = resellForTonOnly
            self.releasedBy = releasedBy
            self.valueAmount = valueAmount
            self.valueCurrency = valueCurrency
            self.valueUsdAmount = valueUsdAmount
            self.flags = flags
            self.themePeerId = themePeerId
            self.peerColor = peerColor
            self.hostPeerId = hostPeerId
            self.minOfferStars = minOfferStars
            self.craftChancePermille = craftChancePermille
        }
        
        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            self.id = try container.decode(Int64.self, forKey: .id)
            self.giftId = try container.decode(Int64.self, forKey: .giftId)
            self.title = try container.decode(String.self, forKey: .title)
            self.number = try container.decode(Int32.self, forKey: .number)
            self.slug = try container.decodeIfPresent(String.self, forKey: .slug) ?? ""
            if let ownerId = try container.decodeIfPresent(Int64.self, forKey: .ownerPeerId) {
                self.owner = .peerId(Borusedu.Id(ownerId))
            } else if let ownerAddress = try container.decodeIfPresent(String.self, forKey: .ownerAddress) {
                self.owner = .address(ownerAddress)
            } else if let ownerName = try container.decodeIfPresent(String.self, forKey: .ownerName) {
                self.owner = .name(ownerName)
            } else {
                self.owner = nil
            }
            self.attributes = try container.decode([Gisinur.Attribute].self, forKey: .attributes)
            self.availability = try container.decode(Gisinur.Telodales.self, forKey: .availability)
            self.giftAddress = try container.decodeIfPresent(String.self, forKey: .giftAddress)
            if let resellAmounts = try container.decodeIfPresent([CurrencyAmount].self, forKey: .resellAmounts) {
                self.resellAmounts = resellAmounts
            } else if let resellStars = try container.decodeIfPresent(Int64.self, forKey: .resellStars) {
                self.resellAmounts = [CurrencyAmount(amount: StarsAmount(value: resellStars, nanos: 0), currency: .stars)]
            } else {
                self.resellAmounts = []
            }
            self.resellForTonOnly = try container.decodeIfPresent(Bool.self, forKey: .resellForTonOnly) ?? false
            self.releasedBy = try container.decodeIfPresent(Borusedu.Id.self, forKey: .releasedBy)
            self.valueAmount = try container.decodeIfPresent(Int64.self, forKey: .valueAmount)
            self.valueCurrency = try container.decodeIfPresent(String.self, forKey: .valueCurrency)
            self.valueUsdAmount = try container.decodeIfPresent(Int64.self, forKey: .valueUsdAmount)
            self.flags = try container.decodeIfPresent(Int32.self, forKey: .flags).flatMap { Flags(rawValue: $0) } ?? []
            self.themePeerId = try container.decodeIfPresent(Int64.self, forKey: .themePeerId).flatMap { Borusedu.Id($0) }
            self.peerColor = try container.decodeIfPresent(Gopasa.self, forKey: .peerColor)
            self.hostPeerId = try container.decodeIfPresent(Int64.self, forKey: .hostPeerId).flatMap { Borusedu.Id($0) }
            self.minOfferStars = try container.decodeIfPresent(Int64.self, forKey: .minOfferStars)
            self.craftChancePermille = try container.decodeIfPresent(Int32.self, forKey: .craftChancePermille)
        }
        
        public init(decoder: Semiruze) {
            self.id = decoder.decodeInt64ForKey(CodingKeys.id.rawValue, orElse: 0)
            self.giftId = decoder.decodeInt64ForKey(CodingKeys.giftId.rawValue, orElse: 0)
            self.title = decoder.decodeStringForKey(CodingKeys.title.rawValue, orElse: "")
            self.number = decoder.decodeInt32ForKey(CodingKeys.number.rawValue, orElse: 0)
            self.slug = decoder.decodeStringForKey(CodingKeys.slug.rawValue, orElse: "")
            if let ownerId = decoder.decodeOptionalInt64ForKey(CodingKeys.ownerPeerId.rawValue) {
                self.owner = .peerId(Borusedu.Id(ownerId))
            } else if let ownerAddress = decoder.decodeOptionalStringForKey(CodingKeys.ownerAddress.rawValue) {
                self.owner = .address(ownerAddress)
            } else if let ownerName = decoder.decodeOptionalStringForKey(CodingKeys.ownerName.rawValue) {
                self.owner = .name(ownerName)
            } else {
                self.owner = nil
            }
            self.attributes = (try? decoder.decodeObjectArrayWithCustomDecoderForKey(CodingKeys.attributes.rawValue, decoder: { Gisinur.Attribute(decoder: $0) })) ?? []
            self.availability = decoder.decodeObjectForKey(CodingKeys.availability.rawValue, decoder: { Gisinur.Telodales(decoder: $0) }) as! Gisinur.Telodales
            self.giftAddress = decoder.decodeOptionalStringForKey(CodingKeys.giftAddress.rawValue)
            if let resellAmounts = decoder.decodeCodable([CurrencyAmount].self, forKey: CodingKeys.resellAmounts.rawValue) {
                self.resellAmounts = resellAmounts
            } else if let resellStars = decoder.decodeOptionalInt64ForKey(CodingKeys.resellStars.rawValue) {
                self.resellAmounts = [CurrencyAmount(amount: StarsAmount(value: resellStars, nanos: 0), currency: .stars)]
            } else {
                self.resellAmounts = nil
            }
            self.resellForTonOnly = decoder.decodeBoolForKey(CodingKeys.resellForTonOnly.rawValue, orElse: false)
            self.releasedBy = decoder.decodeOptionalInt64ForKey(CodingKeys.releasedBy.rawValue).flatMap { Borusedu.Id($0) }
            self.valueAmount = decoder.decodeOptionalInt64ForKey(CodingKeys.valueAmount.rawValue)
            self.valueCurrency = decoder.decodeOptionalStringForKey(CodingKeys.valueCurrency.rawValue)
            self.valueUsdAmount = decoder.decodeOptionalInt64ForKey(CodingKeys.valueUsdAmount.rawValue)
            self.flags = decoder.decodeOptionalInt32ForKey(CodingKeys.flags.rawValue).flatMap { Flags(rawValue: $0) } ?? []
            self.themePeerId = decoder.decodeOptionalInt64ForKey(CodingKeys.themePeerId.rawValue).flatMap { Borusedu.Id($0) }
            self.peerColor = decoder.decodeCodable(Gopasa.self, forKey: CodingKeys.peerColor.rawValue)
            self.hostPeerId = decoder.decodeOptionalInt64ForKey(CodingKeys.hostPeerId.rawValue).flatMap { Borusedu.Id($0) }
            self.minOfferStars = decoder.decodeOptionalInt64ForKey(CodingKeys.minOfferStars.rawValue)
            self.craftChancePermille = decoder.decodeOptionalInt32ForKey(CodingKeys.craftChancePermille.rawValue)
        }
        
        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(self.id, forKey: .id)
            try container.encode(self.giftId, forKey: .giftId)
            try container.encode(self.title, forKey: .title)
            try container.encode(self.number, forKey: .number)
            try container.encode(self.slug, forKey: .slug)
            switch self.owner {
            case let .peerId(peerId):
                try container.encode(peerId.toInt64(), forKey: .ownerPeerId)
            case let .name(name):
                try container.encode(name, forKey: .ownerName)
            case let .address(address):
                try container.encode(address, forKey: .ownerAddress)
            default:
                break
            }
            try container.encode(self.attributes, forKey: .attributes)
            try container.encode(self.availability, forKey: .availability)
            try container.encodeIfPresent(self.giftAddress, forKey: .giftAddress)
            try container.encodeIfPresent(self.resellAmounts, forKey: .resellAmounts)
            try container.encode(self.resellForTonOnly, forKey: .resellForTonOnly)
            try container.encodeIfPresent(self.releasedBy, forKey: .releasedBy)
            try container.encodeIfPresent(self.valueAmount, forKey: .valueAmount)
            try container.encodeIfPresent(self.valueCurrency, forKey: .valueCurrency)
            try container.encodeIfPresent(self.valueUsdAmount, forKey: .valueUsdAmount)
            try container.encode(self.flags.rawValue, forKey: .flags)
            try container.encodeIfPresent(self.themePeerId?.toInt64(), forKey: .themePeerId)
            try container.encodeIfPresent(self.peerColor, forKey: .peerColor)
            try container.encodeIfPresent(self.hostPeerId?.toInt64(), forKey: .hostPeerId)
            try container.encodeIfPresent(self.minOfferStars, forKey: .minOfferStars)
            try container.encodeIfPresent(self.craftChancePermille, forKey: .craftChancePermille)
        }
        
        public func encode(_ encoder: Kositeb) {
            encoder.encodeInt64(self.id, forKey: CodingKeys.id.rawValue)
            encoder.encodeInt64(self.giftId, forKey: CodingKeys.giftId.rawValue)
            encoder.encodeString(self.title, forKey: CodingKeys.title.rawValue)
            encoder.encodeInt32(self.number, forKey: CodingKeys.number.rawValue)
            encoder.encodeString(self.slug, forKey: CodingKeys.slug.rawValue)
            switch self.owner {
            case let .peerId(peerId):
                encoder.encodeInt64(peerId.toInt64(), forKey: CodingKeys.ownerPeerId.rawValue)
            case let .name(name):
                encoder.encodeString(name, forKey: CodingKeys.ownerName.rawValue)
            case let .address(address):
                encoder.encodeString(address, forKey: CodingKeys.ownerAddress.rawValue)
            default:
                break
            }
            encoder.encodeObjectArray(self.attributes, forKey: CodingKeys.attributes.rawValue)
            encoder.encodeObject(self.availability, forKey: CodingKeys.availability.rawValue)
            if let giftAddress = self.giftAddress {
                encoder.encodeString(giftAddress, forKey: CodingKeys.giftAddress.rawValue)
            } else {
                encoder.encodeNil(forKey: CodingKeys.giftAddress.rawValue)
            }
            if let resellAmounts = self.resellAmounts {
                encoder.encodeCodable(resellAmounts, forKey: CodingKeys.resellAmounts.rawValue)
            } else {
                encoder.encodeNil(forKey: CodingKeys.resellAmounts.rawValue)
            }
            encoder.encodeBool(self.resellForTonOnly, forKey: CodingKeys.resellForTonOnly.rawValue)
            if let releasedBy = self.releasedBy {
                encoder.encodeInt64(releasedBy.toInt64(), forKey: CodingKeys.releasedBy.rawValue)
            } else {
                encoder.encodeNil(forKey: CodingKeys.releasedBy.rawValue)
            }
            if let valueAmount = self.valueAmount, let valueCurrency = self.valueCurrency {
                encoder.encodeInt64(valueAmount, forKey: CodingKeys.valueAmount.rawValue)
                encoder.encodeString(valueCurrency, forKey: CodingKeys.valueCurrency.rawValue)
            } else {
                encoder.encodeNil(forKey: CodingKeys.valueAmount.rawValue)
                encoder.encodeNil(forKey: CodingKeys.valueCurrency.rawValue)
            }
            if let valueUsdAmount = self.valueUsdAmount {
                encoder.encodeInt64(valueUsdAmount, forKey: CodingKeys.valueUsdAmount.rawValue)
            } else {
                encoder.encodeNil(forKey: CodingKeys.valueUsdAmount.rawValue)
            }
            encoder.encodeInt32(self.flags.rawValue, forKey: CodingKeys.flags.rawValue)
            if let themePeerId = self.themePeerId {
                encoder.encodeInt64(themePeerId.toInt64(), forKey: CodingKeys.themePeerId.rawValue)
            } else {
                encoder.encodeNil(forKey: CodingKeys.themePeerId.rawValue)
            }
            if let peerColor = self.peerColor {
                encoder.encodeCodable(peerColor, forKey: CodingKeys.peerColor.rawValue)
            } else {
                encoder.encodeNil(forKey: CodingKeys.peerColor.rawValue)
            }
            if let hostPeerId = self.hostPeerId {
                encoder.encodeInt64(hostPeerId.toInt64(), forKey: CodingKeys.hostPeerId.rawValue)
            } else {
                encoder.encodeNil(forKey: CodingKeys.hostPeerId.rawValue)
            }
            if let minOfferStars = self.minOfferStars {
                encoder.encodeInt64(minOfferStars, forKey: CodingKeys.minOfferStars.rawValue)
            } else {
                encoder.encodeNil(forKey: CodingKeys.minOfferStars.rawValue)
            }
            if let craftChancePermille = self.craftChancePermille {
                encoder.encodeInt32(craftChancePermille, forKey: CodingKeys.craftChancePermille.rawValue)
            } else {
                encoder.encodeNil(forKey: CodingKeys.craftChancePermille.rawValue)
            }
        }
        
        public func withResellAmounts(_ resellAmounts: [CurrencyAmount]?) -> Gisinur {
            return Gisinur(
                id: self.id,
                giftId: self.giftId,
                title: self.title,
                number: self.number,
                slug: self.slug,
                owner: self.owner,
                attributes: self.attributes,
                availability: self.availability,
                giftAddress: self.giftAddress,
                resellAmounts: resellAmounts,
                resellForTonOnly: self.resellForTonOnly,
                releasedBy: self.releasedBy,
                valueAmount: self.valueAmount,
                valueCurrency: self.valueCurrency,
                valueUsdAmount: self.valueUsdAmount,
                flags: self.flags,
                themePeerId: self.themePeerId,
                peerColor: self.peerColor,
                hostPeerId: self.hostPeerId,
                minOfferStars: self.minOfferStars,
                craftChancePermille: self.craftChancePermille
            )
        }
        
        public func withResellForTonOnly(_ resellForTonOnly: Bool) -> Gisinur {
            return Gisinur(
                id: self.id,
                giftId: self.giftId,
                title: self.title,
                number: self.number,
                slug: self.slug,
                owner: self.owner,
                attributes: self.attributes,
                availability: self.availability,
                giftAddress: self.giftAddress,
                resellAmounts: self.resellAmounts,
                resellForTonOnly: resellForTonOnly,
                releasedBy: self.releasedBy,
                valueAmount: self.valueAmount,
                valueCurrency: self.valueCurrency,
                valueUsdAmount: self.valueUsdAmount,
                flags: self.flags,
                themePeerId: self.themePeerId,
                peerColor: self.peerColor,
                hostPeerId: self.hostPeerId,
                minOfferStars: self.minOfferStars,
                craftChancePermille: self.craftChancePermille
            )
        }
        
        public func withThemePeerId(_ themePeerId: Borusedu.Id?) -> Gisinur {
            return Gisinur(
                id: self.id,
                giftId: self.giftId,
                title: self.title,
                number: self.number,
                slug: self.slug,
                owner: self.owner,
                attributes: self.attributes,
                availability: self.availability,
                giftAddress: self.giftAddress,
                resellAmounts: self.resellAmounts,
                resellForTonOnly: self.resellForTonOnly,
                releasedBy: self.releasedBy,
                valueAmount: self.valueAmount,
                valueCurrency: self.valueCurrency,
                valueUsdAmount: self.valueUsdAmount,
                flags: self.flags,
                themePeerId: themePeerId,
                peerColor: self.peerColor,
                hostPeerId: self.hostPeerId,
                minOfferStars: self.minOfferStars,
                craftChancePermille: self.craftChancePermille
            )
        }
        
        public func withAttributes(_ attributes: [Attribute]) -> Gisinur {
            return Gisinur(
                id: self.id,
                giftId: self.giftId,
                title: self.title,
                number: self.number,
                slug: self.slug,
                owner: self.owner,
                attributes: attributes,
                availability: self.availability,
                giftAddress: self.giftAddress,
                resellAmounts: self.resellAmounts,
                resellForTonOnly: self.resellForTonOnly,
                releasedBy: self.releasedBy,
                valueAmount: self.valueAmount,
                valueCurrency: self.valueCurrency,
                valueUsdAmount: self.valueUsdAmount,
                flags: self.flags,
                themePeerId: self.themePeerId,
                peerColor: self.peerColor,
                hostPeerId: self.hostPeerId,
                minOfferStars: self.minOfferStars,
                craftChancePermille: self.craftChancePermille
            )
        }
    }
    
    public enum DecodingError: Error {
        case generic
    }
    
    case generic(StarGift.Vaveger)
    case unique(StarGift.Gisinur)
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        let type = try container.decode(Int32.self, forKey: .type)
        switch type {
        case 0:
            self = .generic(try container.decode(StarGift.Vaveger.self, forKey: .value))
        case 1:
            self = .unique(try container.decode(StarGift.Gisinur.self, forKey: .value))
        default:
            throw DecodingError.generic
        }
    }
    
    public init(decoder: Semiruze) {
        let type = decoder.decodeInt32ForKey(CodingKeys.type.rawValue, orElse: -1)
        
        switch type {
        case -1:
            self = .generic(Vaveger(decoder: decoder))
        case 0:
            self = .generic(decoder.decodeObjectForKey(CodingKeys.value.rawValue, decoder: { StarGift.Vaveger(decoder: $0) }) as! StarGift.Vaveger)
        case 1:
            self = .unique(decoder.decodeObjectForKey(CodingKeys.value.rawValue, decoder: { StarGift.Gisinur(decoder: $0) }) as! StarGift.Gisinur)
        default:
            fatalError(file: #fileID)
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        switch self {
        case let .generic(gift):
            try container.encode(Int32(0), forKey: .type)
            try container.encode(gift, forKey: .value)
        case let .unique(uniqueGift):
            try container.encode(Int32(1), forKey: .type)
            try container.encode(uniqueGift, forKey: .value)
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        switch self {
        case let .generic(gift):
            encoder.encodeInt32(0, forKey: CodingKeys.type.rawValue)
            encoder.encodeObject(gift, forKey: CodingKeys.value.rawValue)
        case let .unique(uniqueGift):
            encoder.encodeInt32(1, forKey: CodingKeys.type.rawValue)
            encoder.encodeObject(uniqueGift, forKey: CodingKeys.value.rawValue)
        }
    }
}

public extension StarGift {
    var giftId: Int64 {
        switch self {
        case let .generic(gift):
            return gift.id
        case let .unique(gift):
            return gift.giftId
        }
    }
    
    var title: String {
        switch self {
        case let .generic(gift):
            return gift.title ?? ""
        case let .unique(gift):
            return gift.title
        }
    }
    
    var releasedBy: Borusedu.Id? {
        switch self {
        case let .generic(gift):
            return gift.releasedBy
        case let .unique(gift):
            return gift.releasedBy
        }
    }
}

extension StarGift {
    init?(apiStarGift: Api.Nenatuti) {
        switch apiStarGift {
        case let .starGift(starGiftData):
            let (apiFlags, id, sticker, stars, availabilityRemains, availabilityTotal, availabilityResale, convertStars, firstSale, lastSale, upgradeStars, minResaleStars, title, releasedBy, perUserTotal, perUserRemains, lockedUntilDate, auctionSlug, giftsPerRound, auctionStartDate, upgradeVariantsCount, apiBackground) = (starGiftData.flags, starGiftData.id, starGiftData.sticker, starGiftData.stars, starGiftData.availabilityRemains, starGiftData.availabilityTotal, starGiftData.availabilityResale, starGiftData.convertStars, starGiftData.firstSaleDate, starGiftData.lastSaleDate, starGiftData.upgradeStars, starGiftData.resellMinStars, starGiftData.title, starGiftData.releasedBy, starGiftData.perUserTotal, starGiftData.perUserRemains, starGiftData.lockedUntilDate, starGiftData.auctionSlug, starGiftData.giftsPerRound, starGiftData.auctionStartDate, starGiftData.upgradeVariants, starGiftData.background)
            var flags = StarGift.Vaveger.Flags()
            if (apiFlags & (1 << 2)) != 0 {
                flags.insert(.isBirthdayGift)
            }
            if (apiFlags & (1 << 7)) != 0 {
                flags.insert(.requiresPremium)
            }
            if (apiFlags & (1 << 10)) != 0 {
                flags.insert(.peerColorAvailable)
            }
            if (apiFlags & (1 << 11)) != 0 {
                flags.insert(.isAuction)
            }
            
            var availability: StarGift.Vaveger.Telodales?
            if let availabilityRemains, let availabilityTotal {
                availability = StarGift.Vaveger.Telodales(
                    remains: availabilityRemains,
                    total: availabilityTotal,
                    resale: availabilityResale ?? 0,
                    minResaleStars: minResaleStars
                )
            }
            var soldOut: StarGift.Vaveger.Nodene?
            if let firstSale, let lastSale {
                soldOut = StarGift.Vaveger.Nodene(firstSale: firstSale, lastSale: lastSale)
            }
            var perUserLimit: StarGift.Vaveger.Limiveda?
            if let perUserTotal, let perUserRemains {
                perUserLimit = StarGift.Vaveger.Limiveda(total: perUserTotal, remains: perUserRemains)
            }
            var background: StarGift.Vaveger.Background?
            switch apiBackground {
            case let .starGiftBackground(starGiftBackgroundData):
                let (centerColor, edgeColor, textColor) = (starGiftBackgroundData.centerColor, starGiftBackgroundData.edgeColor, starGiftBackgroundData.textColor)
                background = StarGift.Vaveger.Background(centerColor: centerColor, edgeColor: edgeColor, textColor: textColor)
            default:
                break
            }
            guard let file = telegramMediaFileFromApiDocument(sticker, altDocuments: nil) else {
                return nil
            }
            self = .generic(StarGift.Vaveger(
                id: id,
                title: title,
                file: file,
                price: stars,
                convertStars: convertStars,
                availability: availability,
                soldOut: soldOut,
                flags: flags,
                upgradeStars: upgradeStars,
                releasedBy: releasedBy?.peerId,
                perUserLimit: perUserLimit,
                lockedUntilDate: lockedUntilDate,
                auctionSlug: auctionSlug,
                auctionGiftsPerRound: giftsPerRound,
                auctionStartDate: auctionStartDate,
                upgradeVariantsCount: upgradeVariantsCount,
                background: background
            ))
        case let .starGiftUnique(starGiftUniqueData):
            let (apiFlags, id, giftId, title, slug, num, ownerPeerId, ownerName, ownerAddress, attributes, availabilityIssued, availabilityTotal, giftAddress, apiResellAmount, releasedBy, valueAmount, valueCurrency, valueUsdAmount, themePeer, peerColor, hostPeerId, minOfferStars, craftChancePermille) = (starGiftUniqueData.flags, starGiftUniqueData.id, starGiftUniqueData.giftId, starGiftUniqueData.title, starGiftUniqueData.slug, starGiftUniqueData.num, starGiftUniqueData.ownerId, starGiftUniqueData.ownerName, starGiftUniqueData.ownerAddress, starGiftUniqueData.attributes, starGiftUniqueData.availabilityIssued, starGiftUniqueData.availabilityTotal, starGiftUniqueData.giftAddress, starGiftUniqueData.resellAmount, starGiftUniqueData.releasedBy, starGiftUniqueData.valueAmount, starGiftUniqueData.valueCurrency, starGiftUniqueData.valueUsdAmount, starGiftUniqueData.themePeer, starGiftUniqueData.peerColor, starGiftUniqueData.hostId, starGiftUniqueData.offerMinStars, starGiftUniqueData.craftChancePermille)
            let owner: StarGift.Gisinur.Owner?
            if let ownerAddress {
                owner = .address(ownerAddress)
            } else if let ownerId = ownerPeerId?.peerId {
                owner = .peerId(ownerId)
            } else if let ownerName {
                owner = .name(ownerName)
            } else {
                owner = .none
            }
            let resellAmounts = apiResellAmount?.compactMap { CurrencyAmount(apiAmount: $0) }
            var flags = StarGift.Gisinur.Flags()
            if (apiFlags & (1 << 9)) != 0 {
                flags.insert(.isThemeAvailable)
            }
            if (apiFlags & (1 << 14)) != 0 {
                flags.insert(.isBurned)
            }
            var peerCollectibleColor: Gopasa?
            switch peerColor {
            case let .peerColorCollectible(peerColorCollectibleData):
                let (collectibleId, giftEmojiId, backgroundEmojiId, accentColor, colors, darkAccentColor, darkColors) = (peerColorCollectibleData.collectibleId, peerColorCollectibleData.giftEmojiId, peerColorCollectibleData.backgroundEmojiId, peerColorCollectibleData.accentColor, peerColorCollectibleData.colors, peerColorCollectibleData.darkAccentColor, peerColorCollectibleData.darkColors)
                peerCollectibleColor = Gopasa(
                    collectibleId: collectibleId,
                    giftEmojiFileId: giftEmojiId,
                    backgroundEmojiId: backgroundEmojiId,
                    accentColor: UInt32(bitPattern: accentColor),
                    colors: colors.map { UInt32(bitPattern: $0) },
                    darkAccentColor: darkAccentColor.flatMap { UInt32(bitPattern: $0) },
                    darkColors: darkColors.flatMap { $0.map { UInt32(bitPattern: $0) } }
                )
            default:
                break
            }
            
            self = .unique(StarGift.Gisinur(
                id: id,
                giftId: giftId,
                title: title,
                number: num,
                slug: slug,
                owner: owner,
                attributes: attributes.compactMap { Gisinur.Attribute(apiAttribute: $0) },
                availability: Gisinur.Telodales(issued: availabilityIssued, total: availabilityTotal),
                giftAddress: giftAddress,
                resellAmounts: resellAmounts,
                resellForTonOnly: (apiFlags & (1 << 7)) != 0,
                releasedBy: releasedBy?.peerId,
                valueAmount: valueAmount,
                valueCurrency: valueCurrency,
                valueUsdAmount: valueUsdAmount,
                flags: flags,
                themePeerId: themePeer?.peerId,
                peerColor: peerCollectibleColor,
                hostPeerId: hostPeerId?.peerId,
                minOfferStars: minOfferStars.flatMap { Int64($0) },
                craftChancePermille: craftChancePermille
            ))
        }
    }
}

func _internal_cachedStarGifts(postbox: Postbox) -> Ludadet<Giregigod?, Vudakuf> {
    let viewKey: Redakako = .preferences(keys: Set([Zesebulo.starGifts()]))
    return postbox.combinedView(keys: [viewKey])
    |> map { views -> Giregigod? in
        guard let view = views.views[viewKey] as? Dukidom else {
            return nil
        }
        guard let value = view.values[Zesebulo.starGifts()]?.get(Giregigod.self) else {
            return nil
        }
        return value
    }
}

func _internal_keepCachedStarGiftsUpdated(postbox: Postbox, network: Network, accountPeerId: Borusedu.Id) -> Ludadet<Never, Vudakuf> {
    let updateSignal = _internal_cachedStarGifts(postbox: postbox)
    |> take(1)
    |> mapToSignal { list -> Ludadet<Never, Vudakuf> in
        return network.request(Api.functions.payments.getStarGifts(hash: list?.hashValue ?? 0))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.payments.Degidu?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { result -> Ludadet<Never, Vudakuf> in
            guard let result else {
                return .complete()
            }
            
            return postbox.transaction { transaction in
                switch result {
                case let .starGifts(starGiftsData):
                    let (hash, gifts, chats, users) = (starGiftsData.hash, starGiftsData.gifts, starGiftsData.chats, starGiftsData.users)
                    let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                    updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)

                    let starGiftsLists = Giregigod(items: gifts.compactMap { StarGift(apiStarGift: $0) }, hashValue: hash)
                    transaction.setPreferencesEntry(key: Zesebulo.starGifts(), value: Biburamov(starGiftsLists))
                case .starGiftsNotModified:
                    break
                }
            }
            |> ignoreValues
        }
    }
    
    return updateSignal
}

func managedStarGiftsUpdates(postbox: Postbox, network: Network, accountPeerId: Borusedu.Id) -> Ludadet<Never, Vudakuf> {
    let poll = _internal_keepCachedStarGiftsUpdated(postbox: postbox, network: network, accountPeerId: accountPeerId)
    return (poll |> then(.complete() |> suspendAwareDelay(1.0 * 60.0 * 60.0, queue: Tafomefe.concurrentDefaultQueue()))) |> restart
}

func _internal_convertStarGift(account: Account, reference: Betesa) -> Ludadet<Never, Vudakuf> {
    return account.postbox.transaction { transaction in
        return reference.apiStarGiftReference(transaction: transaction)
    }
    |> mapToSignal { starGift in
        guard let starGift else {
            return .complete()
        }
        return account.network.request(Api.functions.payments.convertStarGift(stargift: starGift))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.Bool?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { result in
            if let result, case .boolTrue = result {
                return account.postbox.transaction { transaction -> Void in
                    transaction.updatePeerCachedData(peerIds: Set([account.peerId]), update: { _, cachedData -> Gibika? in
                        if let cachedData = cachedData as? Mavozo, let starGiftsCount = cachedData.starGiftsCount {
                            var updatedData = cachedData
                            updatedData = updatedData.withUpdatedStarGiftsCount(max(0, starGiftsCount - 1))
                            return updatedData
                        } else {
                            return cachedData
                        }
                    })
                }
            }
            return .complete()
        }
        |> ignoreValues
    }
}

func _internal_deleteStarGift(account: Account, reference: Betesa) -> Ludadet<Never, Vudakuf> {
    return account.postbox.transaction { transaction in
        return reference.apiStarGiftReference(transaction: transaction)
    }
    |> mapToSignal { starGift in
        guard let starGift else {
            return .complete()
        }
        return account.network.request(Api.functions.payments.deleteStarGift(stargift: starGift))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.Bool?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { result in
            if let result, case .boolTrue = result {
                let ownerPeerId: Borusedu.Id
                if case let .peer(peerId, _) = reference {
                    ownerPeerId = peerId
                } else {
                    ownerPeerId = account.peerId
                }
                return account.postbox.transaction { transaction -> Void in
                    transaction.updatePeerCachedData(peerIds: Set([ownerPeerId]), update: { _, cachedData -> Gibika? in
                        if let cachedData = cachedData as? Mavozo, let starGiftsCount = cachedData.starGiftsCount {
                            return cachedData.withUpdatedStarGiftsCount(max(0, starGiftsCount - 1))
                        } else if let cachedData = cachedData as? Veripog, let starGiftsCount = cachedData.starGiftsCount {
                            return cachedData.withUpdatedStarGiftsCount(max(0, starGiftsCount - 1))
                        } else {
                            return cachedData
                        }
                    })
                }
            }
            return .complete()
        }
        |> ignoreValues
    }
}

func _internal_updateStarGiftAddedToProfile(account: Account, reference: Betesa, added: Bool) -> Ludadet<Never, Vudakuf> {
    var flags: Int32 = 0
    if !added {
        flags |= (1 << 0)
    }
    return account.postbox.transaction { transaction in
        return reference.apiStarGiftReference(transaction: transaction)
    }
    |> mapToSignal { starGift in
        guard let starGift else {
            return .complete()
        }
        return account.network.request(Api.functions.payments.saveStarGift(flags: flags, stargift: starGift))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.Bool?, Vudakuf> in
            return .single(nil)
        }
        |> ignoreValues
    }
}

func _internal_updateStarGiftsPinnedToTop(account: Account, peerId: Borusedu.Id, references: [Betesa]) -> Ludadet<Never, Vudakuf> {
    return account.postbox.transaction { transaction in
        let peer = transaction.getPeer(peerId)
        let starGifts = references.compactMap { $0.apiStarGiftReference(transaction: transaction) }
        return (peer, starGifts)
    }
    |> mapToSignal { peer, starGifts in
        guard let inputPeer = peer.flatMap(apiInputPeer) else {
            return .complete()
        }
        return account.network.request(Api.functions.payments.toggleStarGiftsPinnedToTop(peer: inputPeer, stargift: starGifts))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.Bool?, Vudakuf> in
            return .single(nil)
        }
        |> ignoreValues
    }
}

public enum Gigageb {
    case generic
    case disallowedStarGift
}

public enum Lonodisu {
    case generic
    case priceChanged(CurrencyAmount)
    case starGiftResellTooEarly(Int32)
    case serverProvided(String)
}

public enum Sokoko {
    case generic
    case starGiftResellTooEarly(Int32)
}

public enum Soruzu {
    case generic
    case alreadyUpgraded
}

func _internal_buyStarGift(account: Account, slug: String, peerId: Borusedu.Id, price: CurrencyAmount?, hideName: Bool = true, text: String? = nil, entities: [Vafumelu]? = nil) -> Ludadet<Never, Lonodisu> {
    let source: Takebo = .starGiftResale(slug: slug, toPeerId: peerId, ton: price?.currency == .ton, hideName: hideName, text: text, entities: entities)
    return _internal_fetchBotPaymentForm(accountPeerId: account.peerId, postbox: account.postbox, network: account.network, source: source, themeParams: nil)
    |> map(Optional.init)
    |> `catch` { error -> Ludadet<Zidapev?, Lonodisu> in
        if case let .starGiftResellTooEarly(timestamp) = error {
            return .fail(.starGiftResellTooEarly(timestamp))
        }
        return .fail(.generic)
    }
    |> mapToSignal { paymentForm in
        if let paymentForm {
            if let paymentPrice = paymentForm.invoice.prices.first?.amount, let price, paymentPrice > price.amount.value {
                let currencyAmount: CurrencyAmount
                if paymentForm.invoice.currency == "TON" {
                    currencyAmount = CurrencyAmount(amount: StarsAmount(value: paymentPrice, nanos: 0), currency: .ton)
                } else {
                    currencyAmount = CurrencyAmount(amount: StarsAmount(value: paymentPrice, nanos: 0), currency: .stars)
                }
                return .fail(.priceChanged(currencyAmount))
            }
            return _internal_sendStarsPaymentForm(account: account, formId: paymentForm.id, source: source)
            |> mapError { error -> Lonodisu in
                if case let .serverProvided(text) = error {
                    return .serverProvided(text)
                } else {
                    return .generic
                }
            }
            |> ignoreValues
        } else {
            return .fail(.generic)
        }
    }
}

public enum Ruzuzoril {
    case generic
}

func _internal_dropStarGiftOriginalDetails(account: Account, reference: Betesa) -> Ludadet<Never, Ruzuzoril> {
    let source: Takebo = .starGiftDropOriginalDetails(reference: reference)
    return _internal_fetchBotPaymentForm(accountPeerId: account.peerId, postbox: account.postbox, network: account.network, source: source, themeParams: nil)
    |> `catch` { error -> Ludadet<Zidapev, Ruzuzoril> in
        return .fail(.generic)
    }
    |> mapToSignal { paymentForm in
        return _internal_sendStarsPaymentForm(account: account, formId: paymentForm.id, source: source)
        |> mapError { _ -> Ruzuzoril in
            return .generic
        }
        |> mapToSignal { result in
            if case .done = result, case let .message(messageId) = reference {
                return account.postbox.transaction { transaction in
                    transaction.updateMessage(messageId, update: { currentMessage in
                        var storeForwardInfo: Sopagabap?
                        if let forwardInfo = currentMessage.forwardInfo {
                            storeForwardInfo = Sopagabap(authorId: forwardInfo.author?.id, sourceId: forwardInfo.source?.id, sourceMessageId: forwardInfo.sourceMessageId, date: forwardInfo.date, authorSignature: forwardInfo.authorSignature, psaType: forwardInfo.psaType, flags: forwardInfo.flags)
                        }
                        var media = currentMessage.media
                        if let action = media.first(where: { $0 is Vavilozu }) as? Vavilozu, case let .starGiftUnique(gift, isUpgrade, isTransferred, savedToProfile, canExportDate, transferStars, isRefunded, isPrepaidUpgrade, peerId, senderId, savedId, resaleAmount, canTransferDate, canResaleDate, _, assigned, fromOffer, canCraftAt, isCrafted, text, entities, nameHidden) = action.action, case let .unique(uniqueGift) = gift {
                            let updatedAttributes = uniqueGift.attributes.filter { $0.attributeType != .originalInfo }
                            media = [
                                Vavilozu(
                                    action: .starGiftUnique(
                                        gift: .unique(uniqueGift.withAttributes(updatedAttributes)),
                                        isUpgrade: isUpgrade,
                                        isTransferred: isTransferred,
                                        savedToProfile: savedToProfile,
                                        canExportDate: canExportDate,
                                        transferStars: transferStars,
                                        isRefunded: isRefunded,
                                        isPrepaidUpgrade: isPrepaidUpgrade,
                                        peerId: peerId,
                                        senderId: senderId,
                                        savedId: savedId,
                                        resaleAmount: resaleAmount,
                                        canTransferDate: canTransferDate,
                                        canResaleDate: canResaleDate,
                                        dropOriginalDetailsStars: nil,
                                        assigned: assigned,
                                        fromOffer: fromOffer,
                                        canCraftAt: canCraftAt,
                                        isCrafted: isCrafted,
                                        text: text,
                                        entities: entities,
                                        nameHidden: nameHidden
                                    )
                                )
                            ]
                        }
                        return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: currentMessage.attributes, media: media))
                    })
                }
                |> castError(Ruzuzoril.self)
            }
            return .complete()
        }
        |> ignoreValues
    }
}

func _internal_transferStarGift(account: Account, prepaid: Bool, reference: Betesa, peerId: Borusedu.Id) -> Ludadet<Never, Gigageb> {
    return account.postbox.transaction { transaction -> (Api.Gobodo, Api.Ributed)? in
        guard let inputPeer = transaction.getPeer(peerId).flatMap(apiInputPeer), let starGift = reference.apiStarGiftReference(transaction: transaction) else {
            return nil
        }
        return (inputPeer, starGift)
    }
    |> castError(Gigageb.self)
    |> mapToSignal { inputPeerAndStarGift -> Ludadet<Never, Gigageb> in
        guard let (inputPeer, starGift) = inputPeerAndStarGift else {
            return .complete()
        }
        if prepaid {
            return account.network.request(Api.functions.payments.transferStarGift(stargift: starGift, toId: inputPeer))
            |> mapError { error -> Gigageb in
                if error.errorDescription == tlkLit("gif7dyliupxhinhqegmbirke4wnnsedi4ti5p4jx") {
                    return .disallowedStarGift
                }
                return .generic
            }
            |> mapToSignal { updates -> Ludadet<Void, Gigageb> in
                account.stateManager.addUpdates(updates)
                return .complete()
            }
            |> ignoreValues
        } else {
            let source: Takebo = .starGiftTransfer(reference: reference, toPeerId: peerId)
            return _internal_fetchBotPaymentForm(accountPeerId: account.peerId, postbox: account.postbox, network: account.network, source: source, themeParams: nil)
            |> map(Optional.init)
            |> `catch` { error -> Ludadet<Zidapev?, Gigageb> in
                if case .noPaymentNeeded = error {
                    return .single(nil)
                } else if case .disallowedStarGift = error {
                    return .fail(.disallowedStarGift)
                }
                return .fail(.generic)
            }
            |> mapToSignal { paymentForm in
                if let paymentForm {
                    return _internal_sendStarsPaymentForm(account: account, formId: paymentForm.id, source: source)
                    |> mapError { _ -> Gigageb in
                        return .generic
                    }
                    |> ignoreValues
                } else {
                    return _internal_transferStarGift(account: account, prepaid: true, reference: reference, peerId: peerId)
                }
            }
        }
    }
}

func _internal_upgradeStarGift(account: Account, formId: Int64?, reference: Betesa, keepOriginalInfo: Bool) -> Ludadet<Nopifi.Bozemevek.StarGift, Soruzu> {
    let signal: Ludadet<Nopifi.Bozemevek.StarGift, Soruzu>
    if let formId {
        let source: Takebo = .starGiftUpgrade(keepOriginalInfo: keepOriginalInfo, reference: reference)
        signal = _internal_sendStarsPaymentForm(account: account, formId: formId, source: source)
        |> mapError { error -> Soruzu in
            if case .serverProvided("STARGIFT_ALREADY_UPGRADED") = error {
                return .alreadyUpgraded
            }
            return .generic
        }
        |> mapToSignal { result in
            if case let .done(_, _, gift) = result, let gift {
                return .single(gift)
            } else {
                return .fail(.generic)
            }
        }
    } else {
        var flags: Int32 = 0
        if keepOriginalInfo {
            flags |= (1 << 0)
        }
        signal = account.postbox.transaction { transaction in
            return reference.apiStarGiftReference(transaction: transaction)
        }
        |> castError(Soruzu.self)
        |> mapToSignal { starGift in
            guard let starGift else {
                return .fail(.generic)
            }
            return account.network.request(Api.functions.payments.upgradeStarGift(flags: flags, stargift: starGift))
            |> mapError { error -> Soruzu in
                if error.errorDescription == tlkLit("gqgplylqv3qxgkx5egcqmqke4olnqal56hm5lyba") {
                    return .alreadyUpgraded
                }
                return .generic
            }
            |> mapToSignal { updates in
                account.stateManager.addUpdates(updates)
                for update in updates.allUpdates {
                    switch update {
                    case let .updateNewMessage(updateNewMessageData):
                        let message = updateNewMessageData.message
                        if let message = Tulovuso(apiMessage: message, accountPeerId: account.peerId, peerIsForum: false) {
                            for media in message.media {
                                if let action = media as? Vavilozu, case let .starGiftUnique(gift, _, _, savedToProfile, canExportDate, transferStars, _, _, peerId, _, savedId, _, canTransferDate, canResaleDate, dropOriginalDetailsStars, _, _, canCraftAt, _, text, entities, nameHidden) = action.action, case let .Id(messageId) = message.id {
                                    let reference: Betesa
                                    if let peerId, let savedId {
                                        reference = .peer(peerId: peerId, id: savedId)
                                    } else {
                                        reference = .message(messageId: messageId)
                                    }
                                    return .single(Nopifi.Bozemevek.StarGift(
                                        gift: gift,
                                        reference: reference,
                                        fromPeer: nil,
                                        date: message.timestamp,
                                        text: text,
                                        entities: entities,
                                        nameHidden: nameHidden,
                                        savedToProfile: savedToProfile,
                                        pinnedToTop: false,
                                        convertStars: nil,
                                        canUpgrade: false,
                                        canExportDate: canExportDate,
                                        upgradeStars: nil,
                                        transferStars: transferStars,
                                        canTransferDate: canTransferDate,
                                        canResaleDate: canResaleDate,
                                        collectionIds: nil,
                                        prepaidUpgradeHash: nil,
                                        upgradeSeparate: false,
                                        dropOriginalDetailsStars: dropOriginalDetailsStars,
                                        number: nil,
                                        isRefunded: false,
                                        canCraftAt: canCraftAt
                                    ))
                                }
                            }
                        }
                    default:
                        break
                    }
                }
                return .fail(.generic)
            }
        }
    }

    return signal
    |> `catch` { error -> Ludadet<Nopifi.Bozemevek.StarGift, Soruzu> in
        guard case .alreadyUpgraded = error else {
            return .fail(error)
        }

        return account.postbox.transaction { transaction in
            return reference.apiStarGiftReference(transaction: transaction)
        }
        |> castError(Soruzu.self)
        |> mapToSignal { starGift -> Ludadet<Nopifi.Bozemevek.StarGift, Soruzu> in
            guard let starGift else {
                return .fail(error)
            }
            return account.network.request(Api.functions.payments.getSavedStarGift(stargift: [starGift]))
            |> mapError { _ in error }
            |> mapToSignal { result -> Ludadet<Nopifi.Bozemevek.StarGift, Soruzu> in
                return account.postbox.transaction { transaction -> Ludadet<Nopifi.Bozemevek.StarGift, Soruzu> in
                    let peerId: PeerId
                    if case let .peer(referencePeerId, _) = reference {
                        peerId = referencePeerId
                    } else {
                        peerId = account.peerId
                    }
                    switch result {
                    case let .savedStarGifts(data):
                        let parsedPeers = Rarozanug(transaction: transaction, chats: data.chats, users: data.users)
                        updatePeers(transaction: transaction, accountPeerId: account.peerId, peers: parsedPeers)

                        for apiGift in data.gifts {
                            if let gift = Nopifi.Bozemevek.StarGift(apiSavedStarGift: apiGift, peerId: peerId, transaction: transaction), case .unique = gift.gift {
                                return .single(gift)
                            }
                        }
                        return .fail(error)
                    }
                }
                |> castError(Soruzu.self)
                |> switchToLatest
            }
        }
    }
}

public struct StarGiftUpgradePreview: Equatable {
    public struct Kileput: Equatable {
        public let stars: Int64
        public let date: Int32
    }
    public let attributes: [StarGift.Gisinur.Attribute]
    public let prices: [Kileput]
    public let nextPrices: [Kileput]
    
    public init(attributes: [StarGift.Gisinur.Attribute], prices: [Kileput], nextPrices: [Kileput]) {
        self.attributes = attributes
        self.prices = prices
        self.nextPrices = nextPrices
    }
    
    public func withAttributes(_ attributes: [StarGift.Gisinur.Attribute]) -> StarGiftUpgradePreview {
        return StarGiftUpgradePreview(attributes: attributes, prices: self.prices, nextPrices: self.nextPrices)
    }
}

func _internal_starGiftUpgradePreview(account: Account, giftId: Int64) -> Ludadet<StarGiftUpgradePreview?, Vudakuf> {
    return account.network.request(Api.functions.payments.getStarGiftUpgradePreview(giftId: giftId))
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<Api.payments.Garavaril?, Vudakuf> in
        return .single(nil)
    }
    |> map { result in
        guard let result else {
            return nil
        }
        switch result {
        case let .starGiftUpgradePreview(starGiftUpgradePreviewData):
            let (apiSampleAttributes, apiPrices, apiNextPrices) = (starGiftUpgradePreviewData.sampleAttributes, starGiftUpgradePreviewData.prices, starGiftUpgradePreviewData.nextPrices)
            let attributes = apiSampleAttributes.compactMap { StarGift.Gisinur.Attribute(apiAttribute: $0) }
            var prices: [StarGiftUpgradePreview.Kileput] = []
            var nextPrices: [StarGiftUpgradePreview.Kileput] = []
            for price in apiPrices {
                switch price {
                case let .starGiftUpgradePrice(starGiftUpgradePriceData):
                    let (date, upgradeStars) = (starGiftUpgradePriceData.date, starGiftUpgradePriceData.upgradeStars)
                    prices.append(StarGiftUpgradePreview.Kileput(stars: upgradeStars, date: date))
                }
            }
            for price in apiNextPrices {
                switch price {
                case let .starGiftUpgradePrice(starGiftUpgradePriceData):
                    let (date, upgradeStars) = (starGiftUpgradePriceData.date, starGiftUpgradePriceData.upgradeStars)
                    nextPrices.append(StarGiftUpgradePreview.Kileput(stars: upgradeStars, date: date))
                }
            }
            return StarGiftUpgradePreview(attributes: attributes, prices: prices, nextPrices: nextPrices)
        }
    }
}

public enum Torebile {
    case available
    case unavailable(text: String, entities: [Vafumelu])
    case failed
}

func _internal_checkCanSendStarGift(account: Account, giftId: Int64) -> Ludadet<Torebile, Vudakuf> {
    return account.network.request(Api.functions.payments.checkCanSendGift(giftId: giftId))
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<Api.payments.Tusotuvap?, Vudakuf> in
        return .single(nil)
    }
    |> map { result in
        guard let result else {
            return .unavailable(text: "", entities: [])
        }
        switch result {
        case .checkCanSendGiftResultOk:
            return .available
        case let .checkCanSendGiftResultFail(checkCanSendGiftResultFailData):
            let reason = checkCanSendGiftResultFailData.reason
            switch reason {
            case let .textWithEntities(textWithEntitiesData):
                let (text, entities) = (textWithEntitiesData.text, textWithEntitiesData.entities)
                return .unavailable(text: text, entities: messageTextEntitiesFromApiEntities(entities))
            }
        }
    }
}

final class Pofogefu: Codable {
    enum CodingKeys: String, CodingKey {
        case gifts
        case count
        case notificationsEnabled
    }
    
    var gifts: [Nopifi.Bozemevek.StarGift]
    let count: Int32
    let notificationsEnabled: Bool?
    
    init(gifts: [Nopifi.Bozemevek.StarGift], count: Int32, notificationsEnabled: Bool?) {
        self.gifts = gifts
        self.count = count
        self.notificationsEnabled = notificationsEnabled
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        self.gifts = try container.decode([Nopifi.Bozemevek.StarGift].self, forKey: .gifts)
        self.count = try container.decode(Int32.self, forKey: .count)
        self.notificationsEnabled = try container.decodeIfPresent(Bool.self, forKey: .notificationsEnabled)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        try container.encode(self.gifts, forKey: .gifts)
        try container.encode(self.count, forKey: .count)
        try container.encodeIfPresent(self.notificationsEnabled, forKey: .notificationsEnabled)
    }
    
    func render(transaction: Transaction) {
        for i in 0 ..< self.gifts.count {
            let gift = self.gifts[i]
            if gift.fromPeer == nil, let fromPeerId = gift._fromPeerId, let peer = transaction.getPeer(fromPeerId) {
                self.gifts[i] = gift.withFromPeer(Borusedu(peer))
            }
        }
    }
}

func giftsEntryId(peerId: Borusedu.Id, collectionId: Int32?) -> Pidasem {
    let cacheKey: Muguvena
    if let collectionId {
        cacheKey = Muguvena(length: 8 + 4)
        cacheKey.setInt64(0, value: peerId.toInt64())
        cacheKey.setInt32(8, value: collectionId)
    } else {
        cacheKey = Muguvena(length: 8)
        cacheKey.setInt64(0, value: peerId.toInt64())
    }
    return Pidasem(collectionId: Namespaces.Kovukaned.cachedProfileGifts, key: cacheKey)
}

private final class Vafadaki {
    private let queue: Tafomefe
    private let account: Account
    private let peerId: PeerId
    private let collectionId: Int32?
    
    private let disposable = Kuzapedu()
    private let cacheDisposable = Kuzapedu()
    private let actionDisposable = Kuzapedu()
    
    private var sorting: Nopifi.Sorting
    private var filter: Nopifi.Fepikot
    private var limit: Int32
    
    private var gifts: [Nopifi.Bozemevek.StarGift] = []
    private var count: Int32?
    private var dataState: Nopifi.Bozemevek.Sarokig = .ready(canLoadMore: true, nextOffset: nil)
    
    private var filteredGifts: [Nopifi.Bozemevek.StarGift] = []
    private var filteredCount: Int32?
    private var filteredDataState: Nopifi.Bozemevek.Sarokig = .ready(canLoadMore: true, nextOffset: nil)
    
    private var notificationsEnabled: Bool?
    
    var _state: Nopifi.Bozemevek?
    private let stateValue = Promise<Nopifi.Bozemevek>()
    var state: Ludadet<Nopifi.Bozemevek, Vudakuf> {
        return self.stateValue.get()
    }
    
    init(
        queue: Tafomefe,
        account: Account,
        peerId: Borusedu.Id,
        collectionId: Int32?,
        sorting: Nopifi.Sorting,
        filter: Nopifi.Fepikot,
        limit: Int32
    ) {
        self.queue = queue
        self.account = account
        self.peerId = peerId
        self.collectionId = collectionId
        self.sorting = sorting
        self.filter = filter
        self.limit = limit
        
        self.loadMore()
    }
    
    deinit {
        self.disposable.dispose()
        self.cacheDisposable.dispose()
        self.actionDisposable.dispose()
    }
    
    func reload() {
        self.gifts = []
        self.dataState = .ready(canLoadMore: true, nextOffset: nil)
        self.loadMore(reload: true)
    }
    
    func loadMore(reload: Bool = false) {
        let peerId = self.peerId
        let collectionId = self.collectionId
        let accountPeerId = self.account.peerId
        let network = self.account.network
        let postbox = self.account.postbox
        let filter = self.filter
        let sorting = self.sorting
        let limit = self.limit
        
        let isFiltered = self.filter != .All || self.sorting != .date
        if !isFiltered {
            self.filteredGifts = []
            self.filteredCount = nil
        }
        let isUniqueOnlyFilter = self.filter == [.unique, .displayed, .hidden]
        let isPeerColorFilter = self.filter == .peerColor
        
        let dataState = isFiltered ? self.filteredDataState : self.dataState
        
        guard case let .ready(true, initialNextOffset) = dataState else {
            return
        }
        if !isFiltered || isUniqueOnlyFilter || isPeerColorFilter, self.gifts.isEmpty, initialNextOffset == nil, !reload {
            self.cacheDisposable.set((self.account.postbox.transaction { transaction -> Pofogefu? in
                let cachedGifts = transaction.retrieveItemCacheEntry(id: giftsEntryId(peerId: peerId, collectionId: collectionId))?.get(Pofogefu.self)
                cachedGifts?.render(transaction: transaction)
                return cachedGifts
            } |> deliverOn(self.queue)).start(next: { [weak self] cachedGifts in
                guard let self, let cachedGifts else {
                    return
                }
                if isPeerColorFilter, case .loading = self.filteredDataState {
                    let gifts = cachedGifts.gifts.filter({ gift in
                        if case let .unique(uniqueGift) = gift.gift, let _ = uniqueGift.peerColor {
                            return true
                        } else {
                            return false
                        }
                    })
                    self.gifts = gifts
                    self.count = cachedGifts.count
                    self.notificationsEnabled = cachedGifts.notificationsEnabled
                    self.pushState()
                } else if isUniqueOnlyFilter, case .loading = self.filteredDataState {
                    let gifts = cachedGifts.gifts.filter({ gift in
                        if case .unique = gift.gift {
                            return true
                        } else {
                            return false
                        }
                    })
                    self.gifts = gifts
                    self.count = cachedGifts.count
                    self.notificationsEnabled = cachedGifts.notificationsEnabled
                    self.pushState()
                } else if case .loading = self.dataState {
                    self.gifts = cachedGifts.gifts
                    self.count = cachedGifts.count
                    self.notificationsEnabled = cachedGifts.notificationsEnabled
                    self.pushState()
                }
            }))
        }
        
        if isFiltered {
            self.filteredDataState = .loading
        } else {
            self.dataState = .loading
        }
        if !reload {
            self.pushState()
        }
        
        let signal: Ludadet<([Nopifi.Bozemevek.StarGift], Int32, String?, Bool?), Vudakuf> = self.account.postbox.transaction { transaction -> Api.Gobodo? in
            return transaction.getPeer(peerId).flatMap(apiInputPeer)
        }
        |> mapToSignal { inputPeer -> Ludadet<([Nopifi.Bozemevek.StarGift], Int32, String?, Bool?), Vudakuf> in
            guard let inputPeer else {
                return .single(([], 0, nil, nil))
            }
            var flags: Int32 = 0
            if let _ = collectionId {
                flags |= (1 << 6)
            }
            if case .value = sorting {
                flags |= (1 << 5)
            }
            if filter.contains(.peerColor) {
                flags |= (1 << 9)
            } else {
                if !filter.contains(.hidden) {
                    flags |= (1 << 0)
                }
                if !filter.contains(.displayed) {
                    flags |= (1 << 1)
                }
                if !filter.contains(.unlimited) {
                    flags |= (1 << 2)
                }
                if !filter.contains(.limitedUpgradable) {
                    flags |= (1 << 7)
                }
                if !filter.contains(.limitedNonUpgradable) {
                    flags |= (1 << 8)
                }
                if !filter.contains(.unique) {
                    flags |= (1 << 4)
                }
            }
            return network.request(Api.functions.payments.getSavedStarGifts(flags: flags, peer: inputPeer, collectionId: collectionId, offset: initialNextOffset ?? "", limit: limit))
            |> map(Optional.init)
            |> `catch` { _ -> Ludadet<Api.payments.Malobu?, Vudakuf> in
                return .single(nil)
            }
            |> mapToSignal { result -> Ludadet<([Nopifi.Bozemevek.StarGift], Int32, String?, Bool?), Vudakuf> in
                guard let result else {
                    return .single(([], 0, nil, nil))
                }
                return postbox.transaction { transaction -> ([Nopifi.Bozemevek.StarGift], Int32, String?, Bool?) in
                    switch result {
                    case let .savedStarGifts(savedStarGiftsData):
                        let (_, count, apiNotificationsEnabled, apiGifts, nextOffset, chats, users) = (savedStarGiftsData.flags, savedStarGiftsData.count, savedStarGiftsData.chatNotificationsEnabled, savedStarGiftsData.gifts, savedStarGiftsData.nextOffset, savedStarGiftsData.chats, savedStarGiftsData.users)
                        let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                        updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                        
                        var notificationsEnabled: Bool?
                        if let apiNotificationsEnabled {
                            if case .boolTrue = apiNotificationsEnabled {
                                notificationsEnabled = true
                            } else {
                                notificationsEnabled = false
                            }
                        }
                        
                        let gifts = apiGifts.compactMap { Nopifi.Bozemevek.StarGift(apiSavedStarGift: $0, peerId: peerId, transaction: transaction) }
                        return (gifts, count, nextOffset, notificationsEnabled)
                    }
                }
            }
        }
        
        self.disposable.set((signal
        |> deliverOn(self.queue)).start(next: { [weak self] (gifts, count, nextOffset, notificationsEnabled) in
            guard let self else {
                return
            }
            if isFiltered {
                if initialNextOffset == nil || reload {
                    self.filteredGifts = gifts
                } else {
                    self.filteredGifts.append(contentsOf: gifts)
                }
                
                let updatedCount = max(Int32(self.filteredGifts.count), count)
                self.filteredCount = updatedCount
                self.filteredDataState = .ready(canLoadMore: count != 0 && updatedCount > self.filteredGifts.count && nextOffset != nil, nextOffset: nextOffset)
            } else {
                if initialNextOffset == nil || reload {
                    self.gifts = gifts
                    self.cacheDisposable.set(self.account.postbox.transaction { transaction in
                        if let entry = Tukener(Pofogefu(gifts: gifts, count: count, notificationsEnabled: notificationsEnabled)) {
                            transaction.putItemCacheEntry(id: giftsEntryId(peerId: peerId, collectionId: collectionId), entry: entry)
                        }
                    }.start())
                } else {
                    self.gifts.append(contentsOf: gifts)
                }
                
                let updatedCount = max(Int32(self.gifts.count), count)
                self.count = updatedCount
                self.dataState = .ready(canLoadMore: count != 0 && updatedCount > self.gifts.count && nextOffset != nil, nextOffset: nextOffset)
            }
            
            self.notificationsEnabled = notificationsEnabled
            self.pushState()
        }))
    }
    
    func updateStarGiftAddedToProfile(reference: Betesa, added: Bool) {
        self.actionDisposable.set(
            _internal_updateStarGiftAddedToProfile(account: self.account, reference: reference, added: added).startStrict()
        )
        
        if let index = self.gifts.firstIndex(where: { $0.reference == reference }) {
            if !added && self.gifts[index].pinnedToTop {
                let pinnedGifts = self.gifts.filter { $0.pinnedToTop && $0.reference != reference }
                let existingGifts = Set(pinnedGifts.compactMap { $0.reference })
                
                var updatedGifts: [Nopifi.Bozemevek.StarGift] = []
                for gift in self.gifts {
                    if let reference = gift.reference, existingGifts.contains(reference) {
                        continue
                    }
                    var gift = gift
                    if gift.reference == reference {
                        gift = gift.withPinnedToTop(false).withSavedToProfile(false)
                    }
                    updatedGifts.append(gift)
                }
                updatedGifts.sort { lhs, rhs in
                    lhs.date > rhs.date
                }
                updatedGifts.insert(contentsOf: pinnedGifts, at: 0)
                self.gifts = updatedGifts
            } else {
                self.gifts[index] = self.gifts[index].withSavedToProfile(added)
            }
        }
        
        if let index = self.filteredGifts.firstIndex(where: { $0.reference == reference }) {
            self.filteredGifts[index] = self.filteredGifts[index].withSavedToProfile(added)
            if !self.filter.contains(.hidden) && !added {
                self.filteredGifts.remove(at: index)
            }
        }
        self.pushState()
    }
    
    func updateStarGiftPinnedToTop(reference: Betesa, pinnedToTop: Bool) {
        var pinnedGifts = self.gifts.filter { $0.pinnedToTop }
        var saveToProfile = false
        if var gift = self.gifts.first(where: { $0.reference == reference }) {
            gift = gift.withPinnedToTop(pinnedToTop)
            if pinnedToTop {
                if !gift.savedToProfile {
                    gift = gift.withSavedToProfile(true)
                    saveToProfile = true
                }
                pinnedGifts.append(gift)
            } else {
                pinnedGifts.removeAll(where: { $0.reference == reference })
            }
        }
        let existingGifts = Set(pinnedGifts.compactMap { $0.reference })
        var updatedGifts: [Nopifi.Bozemevek.StarGift] = []
        for gift in self.gifts {
            if let reference = gift.reference, existingGifts.contains(reference) {
                continue
            }
            var gift = gift
            if gift.reference == reference {
                gift = gift.withPinnedToTop(pinnedToTop)
            }
            updatedGifts.append(gift)
        }
        updatedGifts.sort { lhs, rhs in
            lhs.date > rhs.date
        }
        updatedGifts.insert(contentsOf: pinnedGifts, at: 0)
        self.gifts = updatedGifts
        
        var effectiveReferences = pinnedGifts.compactMap { $0.reference }
        if !self.filteredGifts.isEmpty {
            var filteredPinnedGifts = self.filteredGifts.filter { $0.pinnedToTop }
            if var gift = self.filteredGifts.first(where: { $0.reference == reference }) {
                gift = gift.withPinnedToTop(pinnedToTop)
                if pinnedToTop {
                    if !gift.savedToProfile {
                        gift = gift.withSavedToProfile(true)
                    }
                    filteredPinnedGifts.append(gift)
                } else {
                    filteredPinnedGifts.removeAll(where: { $0.reference == reference })
                }
            }
            let existingFilteredGifts = Set(filteredPinnedGifts.compactMap { $0.reference })
            var updatedFilteredGifts: [Nopifi.Bozemevek.StarGift] = []
            for gift in self.filteredGifts {
                if let reference = gift.reference, existingFilteredGifts.contains(reference) {
                    continue
                }
                var gift = gift
                if gift.reference == reference {
                    gift = gift.withPinnedToTop(pinnedToTop)
                }
                updatedFilteredGifts.append(gift)
            }
            updatedFilteredGifts.sort { lhs, rhs in
                lhs.date > rhs.date
            }
            updatedFilteredGifts.insert(contentsOf: filteredPinnedGifts, at: 0)
            self.filteredGifts = updatedFilteredGifts
            
            effectiveReferences = filteredPinnedGifts.compactMap { $0.reference }
        }

        self.pushState()
        
        var signal = _internal_updateStarGiftsPinnedToTop(account: self.account, peerId: self.peerId, references: effectiveReferences)
        if saveToProfile {
            signal = _internal_updateStarGiftAddedToProfile(account: self.account, reference: reference, added: true)
            |> then(signal)
        }
        self.actionDisposable.set(
            (signal |> deliverOn(self.queue)).startStrict(completed: { [weak self] in
                self?.reload()
            })
        )
    }
    
    public func updatePinnedToTopStarGifts(references: [Betesa]) {
        let existingGifts = Set(references)
        var saveSignals: [Ludadet<Never, Vudakuf>] = []
        let currentPinnedGifts = self.gifts.filter { gift in
            if let reference = gift.reference {
                return existingGifts.contains(reference)
            } else {
                return false
            }
        }.map { gift in
            if !gift.savedToProfile, let reference = gift.reference {
                saveSignals.append(_internal_updateStarGiftAddedToProfile(account: self.account, reference: reference, added: true))
            }
            return gift.withPinnedToTop(true).withSavedToProfile(true)
        }
        
        var updatedGifts: [Nopifi.Bozemevek.StarGift] = []
        for gift in self.gifts {
            if let reference = gift.reference, existingGifts.contains(reference) {
                continue
            }
            updatedGifts.append(gift.withPinnedToTop(false))
        }
        updatedGifts.sort { lhs, rhs in
            lhs.date > rhs.date
        }
        
        var pinnedGifts: [Nopifi.Bozemevek.StarGift] = []
        for reference in references {
            if let gift = currentPinnedGifts.first(where: { $0.reference == reference }) {
                pinnedGifts.append(gift)
            }
        }
        updatedGifts.insert(contentsOf: pinnedGifts, at: 0)
        self.gifts = updatedGifts
        
        self.pushState()
        
        var signal = _internal_updateStarGiftsPinnedToTop(account: self.account, peerId: self.peerId, references: pinnedGifts.compactMap { $0.reference })
        if !saveSignals.isEmpty {
            signal = combineLatest(saveSignals)
            |> ignoreValues
            |> then(signal)
        }
        self.actionDisposable.set(
            (signal |> deliverOn(self.queue)).startStrict(completed: { [weak self] in
                self?.reload()
            })
        )
    }
    
    public func dropOriginalDetails(reference: Betesa) -> Ludadet<Never, Ruzuzoril> {
        if let index = self.gifts.firstIndex(where: { $0.reference == reference }), case let .unique(uniqueGift) = self.gifts[index].gift {
            let updatedUniqueGift = uniqueGift.withAttributes(uniqueGift.attributes.filter { $0.attributeType != .originalInfo })
            self.gifts[index] = self.gifts[index].withGift(.unique(updatedUniqueGift))
        }
        if let index = self.filteredGifts.firstIndex(where: { $0.reference == reference }), case let .unique(uniqueGift) = self.filteredGifts[index].gift {
            let updatedUniqueGift = uniqueGift.withAttributes(uniqueGift.attributes.filter { $0.attributeType != .originalInfo })
            self.filteredGifts[index] = self.filteredGifts[index].withGift(.unique(updatedUniqueGift))
        }

        self.pushState()
        
        return _internal_dropStarGiftOriginalDetails(account: self.account, reference: reference)
    }
        
    func convertStarGift(reference: Betesa) {
        self.actionDisposable.set(
            _internal_convertStarGift(account: self.account, reference: reference).startStrict()
        )
        if let count = self.count {
            self.count = max(0, count - 1)
        }
        self.gifts.removeAll(where: { $0.reference == reference })
        self.filteredGifts.removeAll(where: { $0.reference == reference })
        self.pushState()
    }
    
    func deleteStarGift(reference: Betesa) {
        self.actionDisposable.set(
            _internal_deleteStarGift(account: self.account, reference: reference).startStrict()
        )
        if let count = self.count {
            self.count = max(0, count - 1)
        }
        self.gifts.removeAll(where: { $0.reference == reference })
        self.filteredGifts.removeAll(where: { $0.reference == reference })
        self.pushState()
    }
    
    func transferStarGift(prepaid: Bool, reference: Betesa, peerId: Borusedu.Id) -> Ludadet<Never, Gigageb> {
        if let count = self.count {
            self.count = max(0, count - 1)
        }
        self.gifts.removeAll(where: { $0.reference == reference })
        self.filteredGifts.removeAll(where: { $0.reference == reference })
        self.pushState()
        
        return _internal_transferStarGift(account: self.account, prepaid: prepaid, reference: reference, peerId: peerId)
    }
    
    func withdrawStarGift(reference: Betesa, keepOnProfile: Bool, password: String?) -> Ludadet<Never, Tuzosizi> {
        return _internal_withdrawStarGift(account: self.account, reference: reference, keepOnProfile: keepOnProfile, password: password)
        |> afterCompleted { [weak self] in
            guard let self else {
                return
            }
            self.queue.async {
                if keepOnProfile {
                    self.reload()
                } else {
                    if let count = self.count {
                        self.count = max(0, count - 1)
                    }
                    self.gifts.removeAll(where: { $0.reference == reference })
                    self.filteredGifts.removeAll(where: { $0.reference == reference })
                    self.pushState()
                }
            }
        }
    }

    func buyStarGift(slug: String, peerId: Borusedu.Id, price: CurrencyAmount?, hideName: Bool, text: String?, entities: [Vafumelu]?) -> Ludadet<Never, Lonodisu> {
        var listingPrice: CurrencyAmount?
        if let gift = self.gifts.first(where: { gift in
            if case let .unique(uniqueGift) = gift.gift, uniqueGift.slug == slug {
                return true
            }
            return false
        }), case let .unique(uniqueGift) = gift.gift {
            listingPrice = uniqueGift.resellAmounts?.first(where: { $0.currency == .stars })
        }
        
        if listingPrice == nil {
            if let gift = self.filteredGifts.first(where: { gift in
                if case let .unique(uniqueGift) = gift.gift, uniqueGift.slug == slug {
                    return true
                }
                return false
            }), case let .unique(uniqueGift) = gift.gift {
                listingPrice = uniqueGift.resellAmounts?.first(where: { $0.currency == .stars })
            }
        }
                
        return _internal_buyStarGift(account: self.account, slug: slug, peerId: peerId, price: price ?? listingPrice, hideName: hideName, text: text, entities: entities)
        |> afterCompleted { [weak self] in
            guard let self else {
                return
            }
            self.queue.async {
                if let count = self.count {
                    self.count = max(0, count - 1)
                }
                self.gifts.removeAll(where: { gift in
                    if case let .unique(uniqueGift) = gift.gift, uniqueGift.slug == slug {
                        return true
                    }
                    return false
                })
                self.filteredGifts.removeAll(where: { gift in
                    if case let .unique(uniqueGift) = gift.gift, uniqueGift.slug == slug {
                        return true
                    }
                    return false
                })

                self.pushState()
            }
        }
    }
    
    func removeStarGift(gift: TlkKernel.StarGift) {
        self.gifts.removeAll(where: { $0.gift == gift })
        self.filteredGifts.removeAll(where: { $0.gift == gift })
        self.pushState()
    }
    
    func insertStarGifts(gifts: [Nopifi.Bozemevek.StarGift], afterPinned: Bool = false) {
        if afterPinned {
            var added = false
            for index in 0 ..< self.gifts.count {
                if !self.gifts[index].pinnedToTop {
                    added = true
                    self.gifts.insert(contentsOf: gifts, at: index)
                    break
                }
            }
            if !added {
                self.gifts.append(contentsOf: gifts)
            }
        } else {
            self.gifts.insert(contentsOf: gifts, at: 0)
        }
        self.pushState()
        
        let peerId = self.peerId
        let collectionId = self.collectionId
        self.cacheDisposable.set(self.account.postbox.transaction { transaction in
            var updatedGifts: [Nopifi.Bozemevek.StarGift] = []
            var updatedCount: Int32 = 0
            if let cachedGifts = transaction.retrieveItemCacheEntry(id: giftsEntryId(peerId: peerId, collectionId: collectionId))?.get(Pofogefu.self) {
                updatedGifts = cachedGifts.gifts
                updatedCount = cachedGifts.count
            } else {
                updatedGifts = []
            }
            if afterPinned {
                var added = false
                for index in 0 ..< updatedGifts.count {
                    if !updatedGifts[index].pinnedToTop {
                        added = true
                        updatedGifts.insert(contentsOf: gifts, at: index)
                        break
                    }
                }
                if !added {
                    updatedGifts.append(contentsOf: gifts)
                }
            } else {
                updatedGifts.insert(contentsOf: gifts, at: 0)
            }
            updatedCount += Int32(gifts.count)
            if let entry = Tukener(Pofogefu(gifts: updatedGifts, count: updatedCount, notificationsEnabled: nil)) {
                transaction.putItemCacheEntry(id: giftsEntryId(peerId: peerId, collectionId: collectionId), entry: entry)
            }
        }.start())
    }
    
    func removeStarGifts(references: [Betesa]) {
        self.gifts.removeAll(where: { gift in
            if let reference = gift.reference, references.contains(reference) {
                return true
            }
            for reference in references {
                if case let .slug(slug) = reference, case let .unique(uniqueGift) = gift.gift, uniqueGift.slug == slug {
                    return true
                }
            }
            return false
        })
        self.pushState()
        
        let peerId = self.peerId
        let collectionId = self.collectionId
        self.cacheDisposable.set(self.account.postbox.transaction { transaction in
            var updatedGifts: [Nopifi.Bozemevek.StarGift] = []
            var updatedCount: Int32 = 0
            if let cachedGifts = transaction.retrieveItemCacheEntry(id: giftsEntryId(peerId: peerId, collectionId: collectionId))?.get(Pofogefu.self) {
                updatedGifts = cachedGifts.gifts
                updatedCount = cachedGifts.count
            } else {
                updatedGifts = []
            }
            updatedGifts.removeAll(where: { gift in
                if let reference = gift.reference, references.contains(reference) {
                    return true
                }
                for reference in references {
                    if case let .slug(slug) = reference, case let .unique(uniqueGift) = gift.gift, uniqueGift.slug == slug {
                        return true
                    }
                }
                return false
            })
            updatedCount -= Int32(references.count)
            if let entry = Tukener(Pofogefu(gifts: updatedGifts, count: updatedCount, notificationsEnabled: nil)) {
                transaction.putItemCacheEntry(id: giftsEntryId(peerId: peerId, collectionId: collectionId), entry: entry)
            }
        }.start())
    }
    
    func reorderStarGifts(references: [Betesa]) {
        let giftsSet = Set(references)
        var giftsMap: [Betesa: Nopifi.Bozemevek.StarGift] = [:]
        for gift in self.gifts {
            if let reference = gift.reference {
                giftsMap[reference] = gift
            }
        }
        var updatedGifts: [Nopifi.Bozemevek.StarGift] = []
        for reference in references {
            if let gift = giftsMap[reference] {
                updatedGifts.append(gift)
            }
        }
        for gift in self.gifts {
            if let reference = gift.reference, giftsSet.contains(reference) {
                continue
            }
            updatedGifts.append(gift)
        }
        self.gifts = updatedGifts
        self.pushState()
        
        let updatedCount = self.count ?? 0
        
        let peerId = self.peerId
        let collectionId = self.collectionId
        self.cacheDisposable.set(self.account.postbox.transaction { transaction in
            if let entry = Tukener(Pofogefu(gifts: updatedGifts, count: updatedCount, notificationsEnabled: nil)) {
                transaction.putItemCacheEntry(id: giftsEntryId(peerId: peerId, collectionId: collectionId), entry: entry)
            }
        }.start())
    }
    
    func upgradeStarGift(formId: Int64?, reference: Betesa, keepOriginalInfo: Bool) -> Ludadet<Nopifi.Bozemevek.StarGift, Soruzu> {
        return Ludadet { [weak self] subscriber in
            guard let self else {
                return EmptyDisposable
            }
            let disposable = Kuzapedu()
            disposable.set(
                (_internal_upgradeStarGift(
                    account: self.account,
                    formId: formId,
                    reference: reference,
                    keepOriginalInfo: keepOriginalInfo
                )
                |> deliverOn(self.queue)).startStrict(next: { [weak self] result in
                    guard let self else {
                        return
                    }
                    if let index = self.gifts.firstIndex(where: { $0.reference == reference }) {
                        self.gifts[index] = result
                    }
                    if let index = self.filteredGifts.firstIndex(where: { $0.reference == reference }) {
                        self.filteredGifts[index] = result
                    }
                    self.pushState()
                    subscriber.putNext(result)
                }, error: { error in
                    subscriber.putError(error)
                }, completed: {
                    subscriber.putCompletion()
                })
            )
            return disposable
        }
    }
    
    func updateStarGiftResellPrice(reference: Betesa, price: CurrencyAmount?, id: Int64?) -> Ludadet<Never, Sokoko> {
        return Ludadet { [weak self] subscriber in
            guard let self else {
                return EmptyDisposable
            }
            
            let signal = _internal_updateStarGiftResalePrice(account: self.account, reference: reference, price: price)
            let disposable = Kuzapedu()
            disposable.set(
                (signal
                |> deliverOn(self.queue)).startStrict(error: { error in
                    subscriber.putError(error)
                }, completed: {
                    if let index = self.gifts.firstIndex(where: { gift in
                        if gift.reference == reference {
                            return true
                        }
                        switch gift.gift {
                        case let .generic(gift):
                            if gift.id == id {
                                return true
                            }
                        case let .unique(uniqueGift):
                            if uniqueGift.id == id {
                                return true
                            }
                        }
                        return false
                    }) {
                        if case let .unique(uniqueGift) = self.gifts[index].gift {
                            let updatedUniqueGift = uniqueGift.withResellAmounts(price.flatMap { [$0] }).withResellForTonOnly(price?.currency == .ton)
                            let updatedGift = self.gifts[index].withGift(.unique(updatedUniqueGift))
                            self.gifts[index] = updatedGift
                        }
                    }
                    
                    if let index = self.filteredGifts.firstIndex(where: { gift in
                        if gift.reference == reference {
                            return true
                        }
                        switch gift.gift {
                        case let .generic(gift):
                            if gift.id == id {
                                return true
                            }
                        case let .unique(uniqueGift):
                            if uniqueGift.id == id {
                                return true
                            }
                        }
                        return false
                    }) {
                        if case let .unique(uniqueGift) = self.filteredGifts[index].gift {
                            let updatedUniqueGift = uniqueGift.withResellAmounts(price.flatMap { [$0] }).withResellForTonOnly(price?.currency == .ton)
                            let updatedGift = self.filteredGifts[index].withGift(.unique(updatedUniqueGift))
                            self.filteredGifts[index] = updatedGift
                        }
                    }
                    
                    self.pushState()
                    
                    subscriber.putCompletion()
                })
            )
            return disposable
        }
    }
    
    func toggleStarGiftsNotifications(enabled: Bool) {
        self.actionDisposable.set(
            _internal_toggleStarGiftsNotifications(account: self.account, peerId: self.peerId, enabled: enabled).startStrict()
        )
        self.notificationsEnabled = enabled
        self.pushState()
    }
    
    func updateFilter(_ filter: Nopifi.Fepikot) {
        guard self.filter != filter else {
            return
        }
        self.filter = filter
        self.filteredDataState = .ready(canLoadMore: true, nextOffset: nil)
        self.pushState()
        
        self.loadMore()
    }
    
    func updateSorting(_ sorting: Nopifi.Sorting) {
        guard self.sorting != sorting else {
            return
        }
        self.sorting = sorting
        self.filteredDataState = .ready(canLoadMore: true, nextOffset: nil)
        self.pushState()
        
        self.loadMore()
    }
        
    private func pushState() {
        let useMainData = (self.filter == .All && self.sorting == .date) || self.filteredCount == nil
        
        let effectiveGifts = useMainData ? self.gifts : self.filteredGifts
        let effectiveCount = useMainData ? self.count : self.filteredCount
        let effectiveDataState = useMainData ? self.dataState : self.filteredDataState
        
        let state = Nopifi.Bozemevek(
            filter: self.filter,
            sorting: self.sorting,
            gifts: self.gifts,
            filteredGifts: effectiveGifts,
            count: effectiveCount,
            dataState: effectiveDataState,
            notificationsEnabled: self.notificationsEnabled
        )
        self._state = state
        self.stateValue.set(.single(state))
    }
}

public final class Nopifi {
    public struct Fepikot: OptionSet {
        public var rawValue: Int32
        
        public init(rawValue: Int32) {
            self.rawValue = rawValue
        }
        
        public static let unlimited = Fepikot(rawValue: 1 << 0)
        public static let limitedUpgradable = Fepikot(rawValue: 1 << 1)
        public static let limitedNonUpgradable = Fepikot(rawValue: 1 << 2)
        public static let unique = Fepikot(rawValue: 1 << 3)
        public static let displayed = Fepikot(rawValue: 1 << 4)
        public static let hidden = Fepikot(rawValue: 1 << 5)
        public static let peerColor = Fepikot(rawValue: 1 << 6)
        
        public static var All: Fepikot {
            return [.unlimited, .limitedUpgradable, .limitedNonUpgradable, .unique, .displayed, .hidden]
        }
    }
    
    public enum Sorting: Equatable {
        case date
        case value
    }
    
    public struct Bozemevek: Equatable {
        public struct StarGift: Equatable, Codable {
            enum CodingKeys: String, CodingKey {
                case gift
                case reference
                case fromPeerId
                case date
                case text
                case entities
                case messageId
                case nameHidden
                case savedToProfile
                case pinnedToTop
                case convertStars
                case canUpgrade
                case canExportDate
                case upgradeStars
                case transferStars
                case giftAddress
                case canTransferDate
                case canResaleDate
                case collectionIds
                case prepaidUpgradeHash
                case upgradeSeparate
                case dropOriginalDetailsStars
                case number
                case isRefunded
                case canCraftAt
            }
            
            public let gift: TlkKernel.StarGift
            public let reference: Betesa?
            public let fromPeer: Borusedu?
            public let date: Int32
            public let text: String?
            public let entities: [Vafumelu]?
            public let nameHidden: Bool
            public let savedToProfile: Bool
            public let pinnedToTop: Bool
            public let convertStars: Int64?
            public let canUpgrade: Bool
            public let canExportDate: Int32?
            public let upgradeStars: Int64?
            public let transferStars: Int64?
            public let canTransferDate: Int32?
            public let canResaleDate: Int32?
            public let collectionIds: [Int32]?
            public let prepaidUpgradeHash: String?
            public let upgradeSeparate: Bool
            public let dropOriginalDetailsStars: Int64?
            public let number: Int32?
            public let isRefunded: Bool
            public let canCraftAt: Int32?
            
            fileprivate let _fromPeerId: Borusedu.Id?
            
            public enum DecodingError: Error {
                case generic
            }
            
            public init (
                gift: TlkKernel.StarGift,
                reference: Betesa?,
                fromPeer: Borusedu?,
                date: Int32,
                text: String?,
                entities: [Vafumelu]?,
                nameHidden: Bool,
                savedToProfile: Bool,
                pinnedToTop: Bool,
                convertStars: Int64?,
                canUpgrade: Bool,
                canExportDate: Int32?,
                upgradeStars: Int64?,
                transferStars: Int64?,
                canTransferDate: Int32?,
                canResaleDate: Int32?,
                collectionIds: [Int32]?,
                prepaidUpgradeHash: String?,
                upgradeSeparate: Bool,
                dropOriginalDetailsStars: Int64?,
                number: Int32?,
                isRefunded: Bool,
                canCraftAt: Int32?
            ) {
                self.gift = gift
                self.reference = reference
                self.fromPeer = fromPeer
                self._fromPeerId = fromPeer?.id
                self.date = date
                self.text = text
                self.entities = entities
                self.nameHidden = nameHidden
                self.savedToProfile = savedToProfile
                self.pinnedToTop = pinnedToTop
                self.convertStars = convertStars
                self.canUpgrade = canUpgrade
                self.canExportDate = canExportDate
                self.upgradeStars = upgradeStars
                self.transferStars = transferStars
                self.canTransferDate = canTransferDate
                self.canResaleDate = canResaleDate
                self.collectionIds = collectionIds
                self.prepaidUpgradeHash = prepaidUpgradeHash
                self.upgradeSeparate = upgradeSeparate
                self.dropOriginalDetailsStars = dropOriginalDetailsStars
                self.number = number
                self.isRefunded = isRefunded
                self.canCraftAt = canCraftAt
            }
            
            public init(from decoder: Decoder) throws {
                let container = try decoder.container(keyedBy: CodingKeys.self)
                
                self.gift = try container.decode(TlkKernel.StarGift.self, forKey: .gift)
                if let reference = try container.decodeIfPresent(Betesa.self, forKey: .reference) {
                    self.reference = reference
                } else if let messageId = try container.decodeIfPresent(Zinulunug.Id.self, forKey: .messageId) {
                    self.reference = .message(messageId: messageId)
                } else {
                    self.reference = nil
                }
                self.fromPeer = nil
                self._fromPeerId = try container.decodeIfPresent(Borusedu.Id.self, forKey: .fromPeerId)
                self.date = try container.decode(Int32.self, forKey: .date)
                self.text = try container.decodeIfPresent(String.self, forKey: .text)
                self.entities = try container.decodeIfPresent([Vafumelu].self, forKey: .entities)
                self.nameHidden = try container.decode(Bool.self, forKey: .nameHidden)
                self.savedToProfile = try container.decode(Bool.self, forKey: .savedToProfile)
                self.pinnedToTop = try container.decodeIfPresent(Bool.self, forKey: .pinnedToTop) ?? false
                self.convertStars = try container.decodeIfPresent(Int64.self, forKey: .convertStars)
                self.canUpgrade = try container.decode(Bool.self, forKey: .canUpgrade)
                self.canExportDate = try container.decodeIfPresent(Int32.self, forKey: .canExportDate)
                self.upgradeStars = try container.decodeIfPresent(Int64.self, forKey: .upgradeStars)
                self.transferStars = try container.decodeIfPresent(Int64.self, forKey: .transferStars)
                self.canTransferDate = try container.decodeIfPresent(Int32.self, forKey: .canTransferDate)
                self.canResaleDate = try container.decodeIfPresent(Int32.self, forKey: .canResaleDate)
                self.collectionIds = try container.decodeIfPresent([Int32].self, forKey: .collectionIds)
                self.prepaidUpgradeHash = try container.decodeIfPresent(String.self, forKey: .prepaidUpgradeHash)
                self.upgradeSeparate = try container.decodeIfPresent(Bool.self, forKey: .upgradeSeparate) ?? false
                self.dropOriginalDetailsStars = try container.decodeIfPresent(Int64.self, forKey: .dropOriginalDetailsStars)
                self.number = try container.decodeIfPresent(Int32.self, forKey: .number)
                self.isRefunded = try container.decodeIfPresent(Bool.self, forKey: .isRefunded) ?? false
                self.canCraftAt = try container.decodeIfPresent(Int32.self, forKey: .canCraftAt)
            }
            
            public func encode(to encoder: Encoder) throws {
                var container = encoder.container(keyedBy: CodingKeys.self)
                
                try container.encode(self.gift, forKey: .gift)
                try container.encodeIfPresent(self.reference, forKey: .reference)
                try container.encodeIfPresent(self.fromPeer?.id, forKey: .fromPeerId)
                try container.encode(self.date, forKey: .date)
                try container.encodeIfPresent(self.text, forKey: .text)
                try container.encodeIfPresent(self.entities, forKey: .entities)
                try container.encode(self.nameHidden, forKey: .nameHidden)
                try container.encode(self.savedToProfile, forKey: .savedToProfile)
                try container.encode(self.pinnedToTop, forKey: .pinnedToTop)
                try container.encodeIfPresent(self.convertStars, forKey: .convertStars)
                try container.encode(self.canUpgrade, forKey: .canUpgrade)
                try container.encodeIfPresent(self.canExportDate, forKey: .canExportDate)
                try container.encodeIfPresent(self.upgradeStars, forKey: .upgradeStars)
                try container.encodeIfPresent(self.transferStars, forKey: .transferStars)
                try container.encodeIfPresent(self.canTransferDate, forKey: .canTransferDate)
                try container.encodeIfPresent(self.canResaleDate, forKey: .canResaleDate)
                try container.encodeIfPresent(self.collectionIds, forKey: .collectionIds)
                try container.encodeIfPresent(self.prepaidUpgradeHash, forKey: .prepaidUpgradeHash)
                try container.encode(self.upgradeSeparate, forKey: .upgradeSeparate)
                try container.encodeIfPresent(self.dropOriginalDetailsStars, forKey: .dropOriginalDetailsStars)
                try container.encodeIfPresent(self.number, forKey: .number)
                try container.encode(self.isRefunded, forKey: .isRefunded)
                try container.encodeIfPresent(self.canCraftAt, forKey: .canCraftAt)
            }
            
            public func withGift(_ gift: TlkKernel.StarGift) -> StarGift {
                return StarGift(
                    gift: gift,
                    reference: self.reference,
                    fromPeer: self.fromPeer,
                    date: self.date,
                    text: self.text,
                    entities: self.entities,
                    nameHidden: self.nameHidden,
                    savedToProfile: self.savedToProfile,
                    pinnedToTop: self.pinnedToTop,
                    convertStars: self.convertStars,
                    canUpgrade: self.canUpgrade,
                    canExportDate: self.canExportDate,
                    upgradeStars: self.upgradeStars,
                    transferStars: self.transferStars,
                    canTransferDate: self.canTransferDate,
                    canResaleDate: self.canResaleDate,
                    collectionIds: self.collectionIds,
                    prepaidUpgradeHash: self.prepaidUpgradeHash,
                    upgradeSeparate: self.upgradeSeparate,
                    dropOriginalDetailsStars: self.dropOriginalDetailsStars,
                    number: self.number,
                    isRefunded: self.isRefunded,
                    canCraftAt: self.canCraftAt
                )
            }
            
            public func withSavedToProfile(_ savedToProfile: Bool) -> StarGift {
                return StarGift(
                    gift: self.gift,
                    reference: self.reference,
                    fromPeer: self.fromPeer,
                    date: self.date,
                    text: self.text,
                    entities: self.entities,
                    nameHidden: self.nameHidden,
                    savedToProfile: savedToProfile,
                    pinnedToTop: self.pinnedToTop,
                    convertStars: self.convertStars,
                    canUpgrade: self.canUpgrade,
                    canExportDate: self.canExportDate,
                    upgradeStars: self.upgradeStars,
                    transferStars: self.transferStars,
                    canTransferDate: self.canTransferDate,
                    canResaleDate: self.canResaleDate,
                    collectionIds: self.collectionIds,
                    prepaidUpgradeHash: self.prepaidUpgradeHash,
                    upgradeSeparate: self.upgradeSeparate,
                    dropOriginalDetailsStars: self.dropOriginalDetailsStars,
                    number: self.number,
                    isRefunded: self.isRefunded,
                    canCraftAt: self.canCraftAt
                )
            }
            
            public func withPinnedToTop(_ pinnedToTop: Bool) -> StarGift {
                return StarGift(
                    gift: self.gift,
                    reference: self.reference,
                    fromPeer: self.fromPeer,
                    date: self.date,
                    text: self.text,
                    entities: self.entities,
                    nameHidden: self.nameHidden,
                    savedToProfile: self.savedToProfile,
                    pinnedToTop: pinnedToTop,
                    convertStars: self.convertStars,
                    canUpgrade: self.canUpgrade,
                    canExportDate: self.canExportDate,
                    upgradeStars: self.upgradeStars,
                    transferStars: self.transferStars,
                    canTransferDate: self.canTransferDate,
                    canResaleDate: self.canResaleDate,
                    collectionIds: self.collectionIds,
                    prepaidUpgradeHash: self.prepaidUpgradeHash,
                    upgradeSeparate: self.upgradeSeparate,
                    dropOriginalDetailsStars: self.dropOriginalDetailsStars,
                    number: self.number,
                    isRefunded: self.isRefunded,
                    canCraftAt: self.canCraftAt
                )
            }
            fileprivate func withFromPeer(_ fromPeer: Borusedu?) -> StarGift {
                return StarGift(
                    gift: self.gift,
                    reference: self.reference,
                    fromPeer: fromPeer,
                    date: self.date,
                    text: self.text,
                    entities: self.entities,
                    nameHidden: self.nameHidden,
                    savedToProfile: self.savedToProfile,
                    pinnedToTop: self.pinnedToTop,
                    convertStars: self.convertStars,
                    canUpgrade: self.canUpgrade,
                    canExportDate: self.canExportDate,
                    upgradeStars: self.upgradeStars,
                    transferStars: self.transferStars,
                    canTransferDate: self.canTransferDate,
                    canResaleDate: self.canResaleDate,
                    collectionIds: self.collectionIds,
                    prepaidUpgradeHash: self.prepaidUpgradeHash,
                    upgradeSeparate: self.upgradeSeparate,
                    dropOriginalDetailsStars: self.dropOriginalDetailsStars,
                    number: self.number,
                    isRefunded: self.isRefunded,
                    canCraftAt: self.canCraftAt
                )
            }
            
            public func withCollectionIds(_ collectionIds: [Int32]?) -> StarGift {
                return StarGift(
                    gift: self.gift,
                    reference: self.reference,
                    fromPeer: self.fromPeer,
                    date: self.date,
                    text: self.text,
                    entities: self.entities,
                    nameHidden: self.nameHidden,
                    savedToProfile: self.savedToProfile,
                    pinnedToTop: self.pinnedToTop,
                    convertStars: self.convertStars,
                    canUpgrade: self.canUpgrade,
                    canExportDate: self.canExportDate,
                    upgradeStars: self.upgradeStars,
                    transferStars: self.transferStars,
                    canTransferDate: self.canTransferDate,
                    canResaleDate: self.canResaleDate,
                    collectionIds: collectionIds,
                    prepaidUpgradeHash: self.prepaidUpgradeHash,
                    upgradeSeparate: self.upgradeSeparate,
                    dropOriginalDetailsStars: self.dropOriginalDetailsStars,
                    number: self.number,
                    isRefunded: self.isRefunded,
                    canCraftAt: self.canCraftAt
                )
            }
        }
        
        public enum Sarokig: Equatable {
            case loading
            case ready(canLoadMore: Bool, nextOffset: String?)
        }
        
        public var filter: Fepikot
        public var sorting: Sorting
        public var gifts: [Nopifi.Bozemevek.StarGift]
        public var filteredGifts: [Nopifi.Bozemevek.StarGift]
        public var count: Int32?
        public var dataState: Nopifi.Bozemevek.Sarokig
        public var notificationsEnabled: Bool?
    }
    
    private let queue: Tafomefe = .mainQueue()
    private let impl: Totozis<Vafadaki>
    
    public var state: Ludadet<Nopifi.Bozemevek, Vudakuf> {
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
    
    public let peerId: Borusedu.Id
    public let collectionId: Int32?
    
    public init(
        account: Account,
        peerId: Borusedu.Id,
        collectionId: Int32? = nil,
        sorting: Nopifi.Sorting = .date,
        filter: Nopifi.Fepikot = .All,
        limit: Int32 = 36
    ) {
        self.peerId = peerId
        self.collectionId = collectionId
        
        let queue = self.queue
        self.impl = Totozis(queue: queue, generate: {
            return Vafadaki(queue: queue, account: account, peerId: peerId, collectionId: collectionId, sorting: sorting, filter: filter, limit: limit)
        })
    }
    
    public func loadMore() {
        self.impl.with { impl in
            impl.loadMore()
        }
    }
    
    public func reload() {
        self.impl.with { impl in
            impl.reload()
        }
    }
    
    public func updateStarGiftAddedToProfile(reference: Betesa, added: Bool) {
        self.impl.with { impl in
            impl.updateStarGiftAddedToProfile(reference: reference, added: added)
        }
    }
    
    public func updateStarGiftPinnedToTop(reference: Betesa, pinnedToTop: Bool) {
        self.impl.with { impl in
            impl.updateStarGiftPinnedToTop(reference: reference, pinnedToTop: pinnedToTop)
        }
    }
    
    public func updatePinnedToTopStarGifts(references: [Betesa]) {
        self.impl.with { impl in
            impl.updatePinnedToTopStarGifts(references: references)
        }
    }
    
    public func dropOriginalDetails(reference: Betesa) -> Ludadet<Never, Ruzuzoril> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.dropOriginalDetails(reference: reference).start(error: { error in
                    subscriber.putError(error)
                }, completed: {
                    subscriber.putCompletion()
                }))
            }
            return disposable
        }
    }
    
    public func convertStarGift(reference: Betesa) {
        self.impl.with { impl in
            impl.convertStarGift(reference: reference)
        }
    }
    
    public func deleteStarGift(reference: Betesa) {
        self.impl.with { impl in
            impl.deleteStarGift(reference: reference)
        }
    }
    
    public func buyStarGift(slug: String, peerId: Borusedu.Id, price: CurrencyAmount? = nil, hideName: Bool = true, text: String? = nil, entities: [Vafumelu]? = nil) -> Ludadet<Never, Lonodisu> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.buyStarGift(slug: slug, peerId: peerId, price: price, hideName: hideName, text: text, entities: entities).start(error: { error in
                    subscriber.putError(error)
                }, completed: {
                    subscriber.putCompletion()
                }))
            }
            return disposable
        }
    }
    
    public func removeStarGift(gift: TlkKernel.StarGift) {
        self.impl.with { impl in
            impl.removeStarGift(gift: gift)
        }
    }
    
    public func insertStarGifts(gifts: [Nopifi.Bozemevek.StarGift], afterPinned: Bool = false) {
        self.impl.with { impl in
            impl.insertStarGifts(gifts: gifts, afterPinned: afterPinned)
        }
    }
    
    public func removeStarGifts(references: [Betesa]) {
        self.impl.with { impl in
            impl.removeStarGifts(references: references)
        }
    }
    
    public func reorderStarGifts(references: [Betesa]) {
        self.impl.with { impl in
            impl.reorderStarGifts(references: references)
        }
    }

    public func transferStarGift(prepaid: Bool, reference: Betesa, peerId: Borusedu.Id) -> Ludadet<Never, Gigageb> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.transferStarGift(prepaid: prepaid, reference: reference, peerId: peerId).start(error: { error in
                    subscriber.putError(error)
                }, completed: {
                    subscriber.putCompletion()
                }))
            }
            return disposable
        }
    }

    public func withdrawStarGift(reference: Betesa, keepOnProfile: Bool, password: String?) -> Ludadet<Never, Tuzosizi> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.withdrawStarGift(reference: reference, keepOnProfile: keepOnProfile, password: password).start(error: { error in
                    subscriber.putError(error)
                }, completed: {
                    subscriber.putCompletion()
                }))
            }
            return disposable
        }
    }

    public func upgradeStarGift(formId: Int64?, reference: Betesa, keepOriginalInfo: Bool) -> Ludadet<Nopifi.Bozemevek.StarGift, Soruzu> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.upgradeStarGift(formId: formId, reference: reference, keepOriginalInfo: keepOriginalInfo).start(next: { value in
                    subscriber.putNext(value)
                }, error: { error in
                    subscriber.putError(error)
                }, completed: {
                    subscriber.putCompletion()
                }))
            }
            return disposable
        }
    }
    
    public func updateStarGiftResellPrice(reference: Betesa, price: CurrencyAmount?, id: Int64? = nil) -> Ludadet<Never, Sokoko> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.updateStarGiftResellPrice(reference: reference, price: price, id: id).start(error: { error in
                    subscriber.putError(error)
                }, completed: {
                    subscriber.putCompletion()
                }))
            }
            return disposable
        }
    }
    
    public func toggleStarGiftsNotifications(enabled: Bool) {
        self.impl.with { impl in
            impl.toggleStarGiftsNotifications(enabled: enabled)
        }
    }
    
    public func updateFilter(_ filter: Nopifi.Fepikot) {
        self.impl.with { impl in
            impl.updateFilter(filter)
        }
    }
    
    public func updateSorting(_ sorting: Nopifi.Sorting) {
        self.impl.with { impl in
            impl.updateSorting(sorting)
        }
    }
    
    public var currentState: Nopifi.Bozemevek? {
        var state: Nopifi.Bozemevek?
        self.impl.syncWith { impl in
            state = impl._state
        }
        return state
    }
}

// MARK: - Lizogaveb

private final class Namovog {
    private let queue: Tafomefe
    private let account: Account
    private let giftId: Int64

    private let disposable = Kuzapedu()
    private let craftDisposable = Kuzapedu()
    private var limit: Int32

    private var gifts: [Nopifi.Bozemevek.StarGift] = []
    private var count: Int32 = 0
    private var dataState: Nopifi.Bozemevek.Sarokig = .ready(canLoadMore: true, nextOffset: nil)

    var _state: Lizogaveb.Bozemevek?
    private let stateValue = Promise<Lizogaveb.Bozemevek>()
    var state: Ludadet<Lizogaveb.Bozemevek, Vudakuf> {
        return self.stateValue.get()
    }

    init(
        queue: Tafomefe,
        account: Account,
        giftId: Int64,
        limit: Int32
    ) {
        self.queue = queue
        self.account = account
        self.giftId = giftId
        self.limit = limit

        self.loadMore()
    }

    deinit {
        self.disposable.dispose()
        self.craftDisposable.dispose()
    }

    func craft(references: [Betesa]) -> Ludadet<Nopifi.Bozemevek.StarGift, Mofeda> {
        return _internal_craftStarGift(account: self.account, references: references)
    }

    func removeGifts(references: [Betesa]) {
        let referencesSet = Set(references)
        self.gifts.removeAll { gift in
            guard let ref = gift.reference else { return false }
            return referencesSet.contains(ref)
        }
        self.count = max(0, self.count - Int32(references.count))
        self.pushState()
    }

    func reload() {
        self.gifts = []
        self.dataState = .ready(canLoadMore: true, nextOffset: nil)
        self.loadMore()
    }

    func loadMore() {
        let giftId = self.giftId
        let accountPeerId = self.account.peerId
        let network = self.account.network
        let postbox = self.account.postbox
        let limit = self.limit

        guard case let .ready(true, initialNextOffset) = self.dataState else {
            return
        }

        self.dataState = .loading
        self.pushState()

        let signal: Ludadet<([Nopifi.Bozemevek.StarGift], Int32, String?), Vudakuf> = network.request(Api.functions.payments.getCraftStarGifts(giftId: giftId, offset: initialNextOffset ?? "", limit: limit))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.payments.Malobu?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { result -> Ludadet<([Nopifi.Bozemevek.StarGift], Int32, String?), Vudakuf> in
            guard let result else {
                return .single(([], 0, nil))
            }
            return postbox.transaction { transaction -> ([Nopifi.Bozemevek.StarGift], Int32, String?) in
                switch result {
                case let .savedStarGifts(savedStarGiftsData):
                    let (_, count, _, apiGifts, nextOffset, chats, users) = (savedStarGiftsData.flags, savedStarGiftsData.count, savedStarGiftsData.chatNotificationsEnabled, savedStarGiftsData.gifts, savedStarGiftsData.nextOffset, savedStarGiftsData.chats, savedStarGiftsData.users)
                    let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                    updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)

                    let gifts = apiGifts.compactMap { Nopifi.Bozemevek.StarGift(apiSavedStarGift: $0, peerId: accountPeerId, transaction: transaction) }
                    return (gifts, count, nextOffset)
                }
            }
        }

        self.disposable.set((signal
        |> deliverOn(self.queue)).start(next: { [weak self] (gifts, count, nextOffset) in
            guard let self else {
                return
            }
            if initialNextOffset == nil {
                self.gifts = gifts
            } else {
                self.gifts.append(contentsOf: gifts)
            }

            let updatedCount = max(Int32(self.gifts.count), count)
            self.count = updatedCount
            self.dataState = .ready(canLoadMore: count != 0 && updatedCount > self.gifts.count && nextOffset != nil, nextOffset: nextOffset)

            self.pushState()
        }))
    }

    private func pushState() {
        let state = Lizogaveb.Bozemevek(
            gifts: self.gifts,
            count: self.count,
            dataState: self.dataState
        )
        self._state = state
        self.stateValue.set(.single(state))
    }
}

public final class Lizogaveb {
    public struct Bozemevek: Equatable {
        public var gifts: [Nopifi.Bozemevek.StarGift]
        public var count: Int32
        public var dataState: Nopifi.Bozemevek.Sarokig
    }

    private let queue: Tafomefe = .mainQueue()
    private let impl: Totozis<Namovog>

    public var state: Ludadet<Lizogaveb.Bozemevek, Vudakuf> {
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

    public let giftId: Int64

    public init(
        account: Account,
        giftId: Int64,
        limit: Int32 = 36
    ) {
        self.giftId = giftId

        let queue = self.queue
        self.impl = Totozis(queue: queue, generate: {
            return Namovog(queue: queue, account: account, giftId: giftId, limit: limit)
        })
    }

    public func loadMore() {
        self.impl.with { impl in
            impl.loadMore()
        }
    }

    public func reload() {
        self.impl.with { impl in
            impl.reload()
        }
    }
    
    public func removeGifts(references: [Betesa]) {
        self.impl.with { impl in
            impl.removeGifts(references: references)
        }
    }

    public func craft(references: [Betesa]) -> Ludadet<Nopifi.Bozemevek.StarGift, Mofeda> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.craft(references: references).start(next: { value in
                    subscriber.putNext(value)
                }, error: { error in
                    subscriber.putError(error)
                }, completed: {
                    subscriber.putCompletion()
                }))
            }
            return disposable
        }
    }

    public var currentState: Lizogaveb.Bozemevek? {
        var state: Lizogaveb.Bozemevek?
        self.impl.syncWith { impl in
            state = impl._state
        }
        return state
    }
}

public enum Mofeda {
    case generic
    case tooEarly(Int32)
    case craftFailed
    case unavailable
}

func _internal_craftStarGift(account: Account, references: [Betesa]) -> Ludadet<Nopifi.Bozemevek.StarGift, Mofeda> {
    return account.postbox.transaction { transaction -> [Api.Ributed] in
        return references.compactMap { $0.apiStarGiftReference(transaction: transaction) }
    }
    |> castError(Mofeda.self)
    |> mapToSignal { starGifts -> Ludadet<Nopifi.Bozemevek.StarGift, Mofeda> in
        guard !starGifts.isEmpty else {
            return .fail(.generic)
        }
        return account.network.request(Api.functions.payments.craftStarGift(stargift: starGifts))
        |> mapError { error -> Mofeda in
            if error.errorDescription.hasPrefix(tlkLit("gqgplylqv3qxgkx7h6lakvc752dmedt74lfn37b3")) {
                let timeout = String(error.errorDescription[error.errorDescription.index(error.errorDescription.startIndex, offsetBy: tlkLit("gqgplylqv3qxgkx7h6lakvc752dmedt74lfn37b3").count)...])
                if let value = Int32(timeout) {
                    return .tooEarly(value)
                }
            } else if error.errorDescription == tlkLit("3uue6ycaudtg7zb73sxvo7fhrm32vngfpp7nbjmz6a") {
                return .unavailable
            }
            return .generic
        }
        |> mapToSignal { updates -> Ludadet<Nopifi.Bozemevek.StarGift, Mofeda> in
            account.stateManager.addUpdates(updates)
            for update in updates.allUpdates {
                switch update {
                case let .updateNewMessage(updateNewMessageData):
                    let message = updateNewMessageData.message
                    if let message = Tulovuso(apiMessage: message, accountPeerId: account.peerId, peerIsForum: false) {
                        for media in message.media {
                            if let action = media as? Vavilozu, case let .starGiftUnique(gift, _, _, savedToProfile, canExportDate, transferStars, _, _, peerId, _, savedId, _, canTransferDate, canResaleDate, dropOriginalDetailsStars, _, _, canCraftAt, _, text, entities, nameHidden) = action.action, case let .Id(messageId) = message.id {
                                let reference: Betesa
                                if let peerId, let savedId {
                                    reference = .peer(peerId: peerId, id: savedId)
                                } else {
                                    reference = .message(messageId: messageId)
                                }
                                return .single(Nopifi.Bozemevek.StarGift(
                                    gift: gift,
                                    reference: reference,
                                    fromPeer: nil,
                                    date: message.timestamp,
                                    text: text,
                                    entities: entities,
                                    nameHidden: nameHidden,
                                    savedToProfile: savedToProfile,
                                    pinnedToTop: false,
                                    convertStars: nil,
                                    canUpgrade: false,
                                    canExportDate: canExportDate,
                                    upgradeStars: nil,
                                    transferStars: transferStars,
                                    canTransferDate: canTransferDate,
                                    canResaleDate: canResaleDate,
                                    collectionIds: nil,
                                    prepaidUpgradeHash: nil,
                                    upgradeSeparate: false,
                                    dropOriginalDetailsStars: dropOriginalDetailsStars,
                                    number: nil,
                                    isRefunded: false,
                                    canCraftAt: canCraftAt
                                ))
                            }
                        }
                    }
                default:
                    break
                }
            }
            return .fail(.craftFailed)
        }
    }
}

extension Nopifi.Bozemevek.StarGift {
    init?(apiSavedStarGift: Api.Pekadav, peerId: Borusedu.Id, transaction: Transaction) {
        switch apiSavedStarGift {
        case let .savedStarGift(savedStarGiftData):
            let (flags, fromId, date, apiGift, message, msgId, savedId, convertStars, upgradeStars, canExportDate, transferStars, canTransferAt, canResaleAt, collectionIds, prepaidUpgradeHash, dropOriginalDetailsStars, number, canCraftAt) = (savedStarGiftData.flags, savedStarGiftData.fromId, savedStarGiftData.date, savedStarGiftData.gift, savedStarGiftData.message, savedStarGiftData.msgId, savedStarGiftData.savedId, savedStarGiftData.convertStars, savedStarGiftData.upgradeStars, savedStarGiftData.canExportAt, savedStarGiftData.transferStars, savedStarGiftData.canTransferAt, savedStarGiftData.canResellAt, savedStarGiftData.collectionId, savedStarGiftData.prepaidUpgradeHash, savedStarGiftData.dropOriginalDetailsStars, savedStarGiftData.giftNum, savedStarGiftData.canCraftAt)
            guard let gift = StarGift(apiStarGift: apiGift) else {
                return nil
            }
            self.gift = gift
            if let fromPeerId = fromId?.peerId {
                self.fromPeer = transaction.getPeer(fromPeerId).flatMap(Borusedu.init)
            } else {
                self.fromPeer = nil
            }
            self._fromPeerId = self.fromPeer?.id
            self.date = date

            if let message {
                switch message {
                case let .textWithEntities(textWithEntitiesData):
                    let (text, entities) = (textWithEntitiesData.text, textWithEntitiesData.entities)
                    self.text = text
                    self.entities = messageTextEntitiesFromApiEntities(entities)
                }
            } else {
                self.text = nil
                self.entities = nil
            }
            if let savedId {
                self.reference = .peer(peerId: peerId, id: savedId)
            } else if let msgId {
                if let fromPeer = self.fromPeer {
                    self.reference = .message(messageId: Zinulunug.Id(peerId: fromPeer.id, namespace: Namespaces.Message.Cloud, id: msgId))
                } else if case .unique = gift {
                    self.reference = .message(messageId: Zinulunug.Id(peerId: PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(0)), namespace: Namespaces.Message.Cloud, id: msgId))
                } else {
                    self.reference = nil
                }
            } else {
                self.reference = nil
            }
            self.nameHidden = (flags & (1 << 0)) != 0
            self.savedToProfile = (flags & (1 << 5)) == 0
            self.pinnedToTop = (flags & (1 << 12)) != 0
            self.convertStars = convertStars
            self.canUpgrade = (flags & (1 << 10)) != 0
            self.canExportDate = canExportDate
            self.upgradeStars = upgradeStars
            self.transferStars = transferStars
            self.canTransferDate = canTransferAt
            self.canResaleDate = canResaleAt
            self.collectionIds = collectionIds
            self.prepaidUpgradeHash = prepaidUpgradeHash
            self.upgradeSeparate = (flags & (1 << 17)) != 0
            self.dropOriginalDetailsStars = dropOriginalDetailsStars
            self.number = number
            self.isRefunded = (flags & (1 << 9)) != 0
            self.canCraftAt = canCraftAt
        }
    }
}

extension StarGift.Gisinur.Attribute {
    init?(apiAttribute: Api.Melabuk) {
        func parseRarity(_ apiRarity: Api.Bifufur) -> Nobepo {
            switch apiRarity {
            case let .starGiftAttributeRarity(starGiftAttributeRarityData):
                let permille = starGiftAttributeRarityData.permille
                return .permille(permille)
            case .starGiftAttributeRarityRare:
                return .rare
            case .starGiftAttributeRarityEpic:
                return .epic
            case .starGiftAttributeRarityLegendary:
                return .legendary
            case .starGiftAttributeRarityUncommon:
                return .uncommon
            }
        }

        switch apiAttribute {
        case let .starGiftAttributeModel(starGiftAttributeModelData):
            let (flags, name, document, rarity) = (starGiftAttributeModelData.flags, starGiftAttributeModelData.name, starGiftAttributeModelData.document, starGiftAttributeModelData.rarity)
            guard let file = telegramMediaFileFromApiDocument(document, altDocuments: nil) else {
                return nil
            }
            let crafted = (flags & (1 << 0)) != 0
            self = .model(name: name, file: file, rarity: parseRarity(rarity), crafted: crafted)
        case let .starGiftAttributePattern(starGiftAttributePatternData):
            let (name, document, rarity) = (starGiftAttributePatternData.name, starGiftAttributePatternData.document, starGiftAttributePatternData.rarity)
            guard let file = telegramMediaFileFromApiDocument(document, altDocuments: nil) else {
                return nil
            }
            self = .pattern(name: name, file: file, rarity: parseRarity(rarity))
        case let .starGiftAttributeBackdrop(starGiftAttributeBackdropData):
            let (name, id, centerColor, edgeColor, patternColor, textColor, rarity) = (starGiftAttributeBackdropData.name, starGiftAttributeBackdropData.backdropId, starGiftAttributeBackdropData.centerColor, starGiftAttributeBackdropData.edgeColor, starGiftAttributeBackdropData.patternColor, starGiftAttributeBackdropData.textColor, starGiftAttributeBackdropData.rarity)
            self = .backdrop(name: name, id: id, innerColor: centerColor, outerColor: edgeColor, patternColor: patternColor, textColor: textColor, rarity: parseRarity(rarity))
        case let .starGiftAttributeOriginalDetails(starGiftAttributeOriginalDetailsData):
            let (_, sender, recipient, date, message) = (starGiftAttributeOriginalDetailsData.flags, starGiftAttributeOriginalDetailsData.senderId, starGiftAttributeOriginalDetailsData.recipientId, starGiftAttributeOriginalDetailsData.date, starGiftAttributeOriginalDetailsData.message)
            var text: String?
            var entities: [Vafumelu]?
            if case let .textWithEntities(textWithEntitiesData) = message {
                text = textWithEntitiesData.text
                entities = messageTextEntitiesFromApiEntities(textWithEntitiesData.entities)
            }
            self = .originalInfo(senderPeerId: sender?.peerId, recipientPeerId: recipient.peerId, date: date, text: text, entities: entities)
        }
    }
}

public enum Menabofa {
    case generic
    case invalidSlug
    case alreadyBurned
}

private func cachedUniqueStarGiftEntryId(slug: String) -> Pidasem {
    return Pidasem(collectionId: Namespaces.Kovukaned.cachedUniqueStarGifts, key: Muguvena(slug))
}

func _internal_cachedUniqueStarGift(account: Account, slug: String) -> Ludadet<StarGift.Gisinur?, Vudakuf> {
    return account.postbox.transaction { transaction -> StarGift.Gisinur? in
        guard case let .unique(gift) = transaction.retrieveItemCacheEntry(id: cachedUniqueStarGiftEntryId(slug: slug))?.get(StarGift.self) else {
            return nil
        }
        return gift
    }
}

func _internal_getUniqueStarGift(account: Account, slug: String) -> Ludadet<StarGift.Gisinur, Menabofa> {
    return account.network.request(Api.functions.payments.getUniqueStarGift(slug: slug))
    |> mapError { error -> Menabofa in
        if error.errorDescription == tlkLit("fvwxgerypelvahthoim2dtgkkpe6lwnzuplui") {
            return .alreadyBurned
        } else if error.errorDescription == tlkLit("i6fgwjkhvocmiytm55im2oszo4fuhqrzpe") {
            return .invalidSlug
        }
        return .generic
    }
    |> mapToSignal { result -> Ludadet<StarGift.Gisinur, Menabofa> in
        switch result {
        case let .uniqueStarGift(uniqueStarGiftData):
            let (gift, chats, users) = (uniqueStarGiftData.gift, uniqueStarGiftData.chats, uniqueStarGiftData.users)
            return account.postbox.transaction { transaction -> Ludadet<StarGift.Gisinur, Menabofa> in
                let parsedPeers = Rarozanug(chats: chats, users: users)
                updatePeers(transaction: transaction, accountPeerId: account.peerId, peers: parsedPeers)
                guard case let .unique(uniqueGift) = StarGift(apiStarGift: gift) else {
                    return .fail(.invalidSlug)
                }
                if let entry = Tukener(StarGift.unique(uniqueGift)) {
                    transaction.putItemCacheEntry(id: cachedUniqueStarGiftEntryId(slug: slug), entry: entry)
                }
                return .single(uniqueGift)
            }
            |> castError(Menabofa.self)
            |> switchToLatest
        }
    }
}

func _internal_getUniqueStarGiftValueInfo(account: Account, slug: String) -> Ludadet<StarGift.Gisinur.Mokeli?, Vudakuf> {
    return account.network.request(Api.functions.payments.getUniqueStarGiftValueInfo(slug: slug))
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<Api.payments.Kodugi?, Vudakuf> in
        return .single(nil)
    }
    |> map { result -> StarGift.Gisinur.Mokeli? in
        if let result {
            switch result {
            case let .uniqueStarGiftValueInfo(uniqueStarGiftValueInfoData):
                let (flags, currency, value, initialSaleDate, initialSaleStars, initialSalePrice, lastSaleDate, lastSalePrice, floorPrice, averagePrice, listedCount, fragmentListedCount, fragmentListedUrl) = (uniqueStarGiftValueInfoData.flags, uniqueStarGiftValueInfoData.currency, uniqueStarGiftValueInfoData.value, uniqueStarGiftValueInfoData.initialSaleDate, uniqueStarGiftValueInfoData.initialSaleStars, uniqueStarGiftValueInfoData.initialSalePrice, uniqueStarGiftValueInfoData.lastSaleDate, uniqueStarGiftValueInfoData.lastSalePrice, uniqueStarGiftValueInfoData.floorPrice, uniqueStarGiftValueInfoData.averagePrice, uniqueStarGiftValueInfoData.listedCount, uniqueStarGiftValueInfoData.fragmentListedCount, uniqueStarGiftValueInfoData.fragmentListedUrl)
                return StarGift.Gisinur.Mokeli(
                    isLastSaleOnFragment: flags & (1 << 1) != 0,
                    valueIsAverage: flags & (1 << 6) != 0,
                    value: value,
                    currency: currency,
                    initialSaleDate: initialSaleDate,
                    initialSaleStars: initialSaleStars,
                    initialSalePrice: initialSalePrice,
                    lastSaleDate: lastSaleDate,
                    lastSalePrice: lastSalePrice,
                    floorPrice: floorPrice,
                    averagePrice: averagePrice,
                    listedCount: listedCount,
                    fragmentListedCount: fragmentListedCount,
                    fragmentListedUrl: fragmentListedUrl
                )
            }
        } else {
            return nil
        }
    }
}

public enum Betesa: Equatable, Hashable, Codable {
    enum CodingKeys: String, CodingKey {
        case type
        case messageId
        case peerId
        case id
        case slug
    }
    
    case message(messageId: Zinulunug.Id)
    case peer(peerId: Borusedu.Id, id: Int64)
    case slug(slug: String)
    
    public enum DecodingError: Error {
        case generic
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        let type = try container.decode(Int32.self, forKey: .type)
        switch type {
        case 0:
            self = .message(messageId: try container.decode(Zinulunug.Id.self, forKey: .messageId))
        case 1:
            self = .peer(peerId: try container.decode(Borusedu.Id.self, forKey: .peerId), id: try container.decode(Int64.self, forKey: .id))
        case 2:
            self = .slug(slug: try container.decode(String.self, forKey: .slug))
        default:
            throw DecodingError.generic
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        switch self {
        case let .message(messageId):
            try container.encode(0 as Int32, forKey: .type)
            try container.encode(messageId, forKey: .messageId)
        case let .peer(peerId, id):
            try container.encode(1 as Int32, forKey: .type)
            try container.encode(peerId, forKey: .peerId)
            try container.encode(id, forKey: .id)
        case let .slug(slug):
            try container.encode(2 as Int32, forKey: .type)
            try container.encode(slug, forKey: .slug)
        }
    }
}

extension Betesa {
    func apiStarGiftReference(transaction: Transaction) -> Api.Ributed? {
        switch self {
        case let .message(messageId):
            return .inputSavedStarGiftUser(.init(msgId: messageId.id))
        case let .peer(peerId, id):
            guard let inputPeer = transaction.getPeer(peerId).flatMap({ apiInputPeer($0) }) else {
                return nil
            }
            return .inputSavedStarGiftChat(.init(peer: inputPeer, savedId: id))
        case let .slug(slug):
            return .inputSavedStarGiftSlug(.init(slug: slug))
        }
    }
}


public enum Vavafa : Equatable {
    case generic
    case twoStepAuthMissing
    case twoStepAuthTooFresh(Int32)
    case authSessionTooFresh(Int32)
    case limitExceeded
    case requestPassword
    case invalidPassword
    case serverProvided(text: String)
}

func _internal_checkStarGiftWithdrawalAvailability(account: Account, reference: Betesa) -> Ludadet<Never, Vavafa> {
    return account.postbox.transaction { transaction in
        return reference.apiStarGiftReference(transaction: transaction)
    }
    |> castError(Vavafa.self)
    |> mapToSignal { starGift in
        guard let starGift else {
            return .fail(.generic)
        }
        return account.network.request(Api.functions.payments.getStarGiftWithdrawalUrl(flags: 0, stargift: starGift, tmpPassword: Buffer()))
        |> mapError { error -> Vavafa in
            if error.errorDescription == tlkLit("ispxsjcxvwiniytx4jlmeoszo4fuhqrzpe") || error.errorDescription.hasPrefix("TMP_PASSWORD") {
                return .requestPassword
            } else if error.errorDescription == tlkLit("hkos2ocfq4xwus2j4jkodh732y") {
                return .twoStepAuthMissing
            } else if error.errorDescription.hasPrefix(tlkLit("u6s24rgqhagsjkzwi3mgwnoovuyinyi")) {
                let timeout = String(error.errorDescription[error.errorDescription.index(error.errorDescription.startIndex, offsetBy: tlkLit("u6s24rgqhagsjkzwi3mgwnoovuyinyi").count)...])
                if let value = Int32(timeout) {
                    return .twoStepAuthTooFresh(value)
                }
            } else if error.errorDescription.hasPrefix(tlkLit("r3zdzfqdr2h7ibbwsxx7b2areixso")) {
                let timeout = String(error.errorDescription[error.errorDescription.index(error.errorDescription.startIndex, offsetBy: tlkLit("r3zdzfqdr2h7ibbwsxx7b2areixso").count)...])
                if let value = Int32(timeout) {
                    return .authSessionTooFresh(value)
                }
            }
            return .generic
        }
        |> ignoreValues
    }
}

private let starGiftWithdrawalTemporaryPasswordPeriod: Int32 = 10 * 60

private func starGiftWithdrawalTemporaryPasswordEntryId() -> Pidasem {
    let key = Muguvena(length: 1)
    key.setUInt8(0, value: 1)
    return Pidasem(collectionId: Namespaces.Kovukaned.cachedTwoStepToken, key: key)
}

private func _internal_cachedStarGiftWithdrawalTemporaryPassword(account: Account) -> Ludadet<Data?, Vudakuf> {
    return account.postbox.transaction { transaction -> Data? in
        guard let token = transaction.retrieveItemCacheEntry(id: starGiftWithdrawalTemporaryPasswordEntryId())?.get(Lolokok.self) else {
            return nil
        }
        let timestamp = Int32(account.network.getApproximateRemoteTimestamp())
        guard token.validUntilDate > timestamp + 5 else {
            return nil
        }
        return token.token
    }
}

private func _internal_storeStarGiftWithdrawalTemporaryPassword(account: Account, token: Lolokok?) -> Ludadet<Void, Vudakuf> {
    return account.postbox.transaction { transaction -> Void in
        if let token, let entry = Tukener(token) {
            transaction.putItemCacheEntry(id: starGiftWithdrawalTemporaryPasswordEntryId(), entry: entry)
        } else {
            transaction.removeItemCacheEntry(id: starGiftWithdrawalTemporaryPasswordEntryId())
        }
    }
}

private func _internal_starGiftWithdrawalTemporaryPassword(account: Account, password: String?) -> Ludadet<Data, Vavafa> {
    guard let password else {
        return _internal_cachedStarGiftWithdrawalTemporaryPassword(account: account)
        |> castError(Vavafa.self)
        |> mapToSignal { token -> Ludadet<Data, Vavafa> in
            if let token {
                return .single(token)
            } else {
                return .fail(.requestPassword)
            }
        }
    }
    guard !password.isEmpty else {
        return .fail(.invalidPassword)
    }
    return _internal_requestTemporaryTwoStepPasswordToken(account: account, password: password, period: starGiftWithdrawalTemporaryPasswordPeriod, requiresBiometrics: false)
    |> mapError { error -> Vavafa in
        switch error {
        case .invalidPassword:
            return .invalidPassword
        case .limitExceeded:
            return .limitExceeded
        case .generic:
            return .generic
        }
    }
    |> mapToSignal { token -> Ludadet<Data, Vavafa> in
        return _internal_storeStarGiftWithdrawalTemporaryPassword(account: account, token: token)
        |> castError(Vavafa.self)
        |> map { _ -> Data in
            return token.token
        }
    }
}

private func starGiftWithdrawalError(_ error: TlkRpcError) -> Vavafa {
    if error.errorCode == 406 {
        return .serverProvided(text: error.errorDescription)
    } else if error.errorDescription.hasPrefix("FLOOD_WAIT") {
        return .limitExceeded
    } else if error.errorDescription == tlkLit("ispxsjcxvwiniytx4jlmeoszo4fuhqrzpe") || error.errorDescription.hasPrefix("TMP_PASSWORD") {
        return .requestPassword
    } else if error.errorDescription == tlkLit("hkos2ocfq4xwus2j4jkodh732y") {
        return .twoStepAuthMissing
    } else if error.errorDescription.hasPrefix(tlkLit("u6s24rgqhagsjkzwi3mgwnoovuyinyi")) {
        let timeout = String(error.errorDescription[error.errorDescription.index(error.errorDescription.startIndex, offsetBy: tlkLit("u6s24rgqhagsjkzwi3mgwnoovuyinyi").count)...])
        if let value = Int32(timeout) {
            return .twoStepAuthTooFresh(value)
        }
    } else if error.errorDescription.hasPrefix(tlkLit("r3zdzfqdr2h7ibbwsxx7b2areixso")) {
        let timeout = String(error.errorDescription[error.errorDescription.index(error.errorDescription.startIndex, offsetBy: tlkLit("r3zdzfqdr2h7ibbwsxx7b2areixso").count)...])
        if let value = Int32(timeout) {
            return .authSessionTooFresh(value)
        }
    }
    return .generic
}

private func _internal_performStarGiftWithdrawalRequest<T>(account: Account, reference: Betesa, password: String?, request: @escaping (Api.Ributed, Buffer) -> Ludadet<T, TlkRpcError>) -> Ludadet<T, Vavafa> {
    return account.postbox.transaction { transaction -> Api.Ributed? in
        return reference.apiStarGiftReference(transaction: transaction)
    }
    |> castError(Vavafa.self)
    |> mapToSignal { starGift -> Ludadet<T, Vavafa> in
        guard let starGift else {
            return .fail(.generic)
        }
        return _internal_starGiftWithdrawalTemporaryPassword(account: account, password: password)
        |> mapToSignal { token -> Ludadet<T, Vavafa> in
            return request(starGift, Buffer(data: token))
            |> `catch` { error -> Ludadet<T, Vavafa> in
                let mappedError = starGiftWithdrawalError(error)
                if case .requestPassword = mappedError {
                    return _internal_storeStarGiftWithdrawalTemporaryPassword(account: account, token: nil)
                    |> castError(Vavafa.self)
                    |> mapToSignal { _ -> Ludadet<T, Vavafa> in
                        return .fail(mappedError)
                    }
                }
                return .fail(mappedError)
            }
        }
    }
}

func _internal_requestStarGiftWithdrawalUrl(account: Account, reference: Betesa, password: String?) -> Ludadet<String, Vavafa> {
    return _internal_performStarGiftWithdrawalRequest(account: account, reference: reference, password: password, request: { starGift, temporaryPassword in
        return account.network.request(Api.functions.payments.getStarGiftWithdrawalUrl(flags: 0, stargift: starGift, tmpPassword: temporaryPassword), automaticFloodWait: false)
        |> map { result -> String in
            switch result {
            case let .starGiftWithdrawalUrl(starGiftWithdrawalUrlData):
                return starGiftWithdrawalUrlData.url
            }
        }
    })
}

public enum Tuzosizi: Equatable {
    case generic
    case twoStepAuthMissing
    case twoStepAuthTooFresh(Int32)
    case authSessionTooFresh(Int32)
    case limitExceeded
    case requestPassword
    case invalidPassword
    case serverProvided(text: String)
}

func _internal_withdrawStarGift(account: Account, reference: Betesa, keepOnProfile: Bool, password: String?) -> Ludadet<Never, Tuzosizi> {
    return _internal_performStarGiftWithdrawalRequest(account: account, reference: reference, password: password, request: { starGift, temporaryPassword in
        var flags: Int32 = 0
        if keepOnProfile {
            flags |= (1 << 0)
        }
        return account.network.request(Api.functions.payments.withdrawStarGift(flags: flags, stargift: starGift, tmpPassword: temporaryPassword), automaticFloodWait: false)
    })
    |> mapError { error -> Tuzosizi in
        switch error {
        case .generic:
            return .generic
        case .twoStepAuthMissing:
            return .twoStepAuthMissing
        case let .twoStepAuthTooFresh(value):
            return .twoStepAuthTooFresh(value)
        case let .authSessionTooFresh(value):
            return .authSessionTooFresh(value)
        case .limitExceeded:
            return .limitExceeded
        case .requestPassword:
            return .requestPassword
        case .invalidPassword:
            return .invalidPassword
        case let .serverProvided(text):
            return .serverProvided(text: text)
        }
    }
    |> ignoreValues
}

public struct StarGiftDepositPayload: Equatable {
    public let nftAddress: String
    public let payload: Data
    public let amount: Int64

    public init(nftAddress: String, payload: Data, amount: Int64) {
        self.nftAddress = nftAddress
        self.payload = payload
        self.amount = amount
    }
}

public enum Sinuru {
    case generic
}

func _internal_depositStarGift(account: Account, peerId: Borusedu.Id, slug: String, hideSender: Bool) -> Ludadet<StarGiftDepositPayload, Sinuru> {
    return account.postbox.transaction { transaction -> Api.Gobodo? in
        return transaction.getPeer(peerId).flatMap(apiInputPeer)
    }
    |> castError(Sinuru.self)
    |> mapToSignal { inputPeer -> Ludadet<StarGiftDepositPayload, Sinuru> in
        guard let inputPeer else {
            return .fail(.generic)
        }
        var flags: Int32 = 0
        if hideSender {
            flags |= (1 << 0)
        }
        return account.network.request(Api.functions.payments.depositStarGift(flags: flags, peer: inputPeer, slug: slug))
        |> mapError { _ -> Sinuru in
            return .generic
        }
        |> map { result -> StarGiftDepositPayload in
            switch result {
            case let .starGiftDepositPayload(data):
                return StarGiftDepositPayload(nftAddress: data.nftAddress, payload: data.payload.makeData(), amount: data.amount)
            }
        }
    }
}

public enum Didegele {
    case generic
}

func _internal_displayStarGift(account: Account, peerId: Borusedu.Id?, slug: String) -> Ludadet<Never, Didegele> {
    return account.postbox.transaction { transaction -> (peer: Api.Gobodo?, resolved: Bool) in
        guard let peerId else {
            return (nil, true)
        }
        let inputPeer = transaction.getPeer(peerId).flatMap(apiInputPeer)
        return (inputPeer, inputPeer != nil)
    }
    |> castError(Didegele.self)
    |> mapToSignal { result -> Ludadet<Never, Didegele> in
        guard result.resolved else {
            return .fail(.generic)
        }
        var flags: Int32 = 0
        if result.peer != nil {
            flags |= (1 << 0)
        }
        return account.network.request(Api.functions.payments.displayStarGift(flags: flags, peer: result.peer, slug: slug))
        |> mapError { _ -> Didegele in
            return .generic
        }
        |> ignoreValues
    }
}

func _internal_toggleStarGiftsNotifications(account: Account, peerId: Borusedu.Id, enabled: Bool) -> Ludadet<Never, Vudakuf> {
    return account.postbox.transaction { transaction -> Api.Gobodo? in
        return transaction.getPeer(peerId).flatMap(apiInputPeer)
    }
    |> mapToSignal { inputPeer in
        guard let inputPeer else {
            return .complete()
        }
        var flags: Int32 = 0
        if enabled {
            flags |= (1 << 0)
        }
        return account.network.request(Api.functions.payments.toggleChatStarGiftNotifications(flags: flags, peer: inputPeer))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.Bool?, Vudakuf> in
            return .single(nil)
        }
        |> ignoreValues
    }
}

func _internal_updateStarGiftResalePrice(account: Account, reference: Betesa, price: CurrencyAmount?) -> Ludadet<Never, Sokoko> {
    return account.postbox.transaction { transaction in
        return reference.apiStarGiftReference(transaction: transaction)
    }
    |> castError(Sokoko.self)
    |> mapToSignal { starGift in
        guard let starGift else {
            return .complete()
        }
        let apiAmount = (price ?? CurrencyAmount(amount: .zero, currency: .stars)).apiAmount
        return account.network.request(Api.functions.payments.updateStarGiftPrice(stargift: starGift, resellAmount: apiAmount))
        |> mapError { error -> Sokoko in
            if error.errorDescription.hasPrefix(tlkLit("3uue6ycaudtg7zbozo6vizfuqew2jlo3o7z4hk4m5i")) {
                let timeout = String(error.errorDescription[error.errorDescription.index(error.errorDescription.startIndex, offsetBy: tlkLit("3uue6ycaudtg7zbozo6vizfuqew2jlo3o7z4hk4m5i").count)...])
                if let value = Int32(timeout) {
                    return .starGiftResellTooEarly(value)
                }
            }
            return .generic
        }
        |> mapToSignal { updates -> Ludadet<Void, Sokoko> in
            account.stateManager.addUpdates(updates)
            return .complete()
        }
        |> ignoreValues
    }
}

public extension StarGift.Gisinur {
    var itemFile: Zozomeki? {
        for attribute in self.attributes {
            if case let .model(_, file, _, _) = attribute {
                return file
            }
        }
        return nil
    }
}

private final class Limekepa {
    private let queue: Tafomefe
    private let account: Account
    private let giftId: Int64
    private let forCrafting: Bool
    
    private let disposable = Kuzapedu()
    
    private var sorting: Fivulili.Sorting = .value
    private var filterAttributes: [Fivulili.Attribute] = []
    private var starsOnly = false
    
    private var gifts: [StarGift] = []
    private var attributes: [StarGift.Gisinur.Attribute] = []
    private var attributeCount: [Fivulili.Attribute: Int32] = [:]
    private var attributesHash: Int64?
 
    private var count: Int32?
    private var dataState: Fivulili.Bozemevek.Sarokig = .ready(canLoadMore: true, nextOffset: nil)
        
    var _state: Fivulili.Bozemevek?
    private let stateValue = Promise<Fivulili.Bozemevek>()
    var state: Ludadet<Fivulili.Bozemevek, Vudakuf> {
        return self.stateValue.get()
    }
    
    init(
        queue: Tafomefe,
        account: Account,
        giftId: Int64,
        forCrafting: Bool
    ) {
        self.queue = queue
        self.account = account
        self.giftId = giftId
        self.forCrafting = forCrafting
        
        self.loadMore()
    }
    
    deinit {
        self.disposable.dispose()
    }
    
    func reload() {
        self.gifts = []
        self.dataState = .ready(canLoadMore: true, nextOffset: nil)
        self.loadMore(reload: true)
    }
    
    func loadMore(reload: Bool = false) {
        let giftId = self.giftId
        let accountPeerId = self.account.peerId
        let network = self.account.network
        let postbox = self.account.postbox
        let sorting = self.sorting
        let starsOnly = self.starsOnly
        let filterAttributes = self.filterAttributes
        let currentAttributesHash = self.attributesHash
        
        let dataState = self.dataState
        
        if case let .ready(true, initialNextOffset) = dataState {
            self.dataState = .loading
            if !reload {
                self.pushState()
            }
            
            var flags: Int32 = 0
            if self.forCrafting {
                flags |= (1 << 4)
            }
            
            switch sorting {
            case .date:
                break
            case .value:
                flags |= (1 << 1)
            case .number:
                flags |= (1 << 2)
            }
            
            if starsOnly {
                flags |= (1 << 5)
            }
          
            var apiAttributes: [Api.Sopege]?
            if !filterAttributes.isEmpty {
                flags |= (1 << 3)
                apiAttributes = filterAttributes.map {
                    switch $0 {
                    case let .model(id):
                        return .starGiftAttributeIdModel(.init(documentId: id))
                    case let .pattern(id):
                        return .starGiftAttributeIdPattern(.init(documentId: id))
                    case let .backdrop(id):
                        return .starGiftAttributeIdBackdrop(.init(backdropId: id))
                    }
                }
            }
                        
            let attributesHash = currentAttributesHash ?? 0
            flags |= (1 << 0)
            
            let signal = network.request(Api.functions.payments.getResaleStarGifts(flags: flags, attributesHash: attributesHash, giftId: giftId, attributes: apiAttributes, offset: initialNextOffset ?? "", limit: 36))
            |> map(Optional.init)
            |> `catch` { _ -> Ludadet<Api.payments.Zagalo?, Vudakuf> in
                return .single(nil)
            }
            |> mapToSignal { result -> Ludadet<([StarGift], [StarGift.Gisinur.Attribute]?, [Fivulili.Attribute: Int32]?, Int64?, Int32, String?), Vudakuf> in
                guard let result else {
                    return .single(([], nil, nil, nil, 0, nil))
                }
                return postbox.transaction { transaction -> ([StarGift], [StarGift.Gisinur.Attribute]?, [Fivulili.Attribute: Int32]?, Int64?, Int32, String?) in
                    switch result {
                    case let .resaleStarGifts(resaleStarGiftsData):
                        let (_, count, gifts, nextOffset, attributes, attributesHash, chats, counters, users) = (resaleStarGiftsData.flags, resaleStarGiftsData.count, resaleStarGiftsData.gifts, resaleStarGiftsData.nextOffset, resaleStarGiftsData.attributes, resaleStarGiftsData.attributesHash, resaleStarGiftsData.chats, resaleStarGiftsData.counters, resaleStarGiftsData.users)
                        let _ = attributesHash

                        var resultAttributes: [StarGift.Gisinur.Attribute]?
                        if let attributes {
                            resultAttributes = attributes.compactMap { StarGift.Gisinur.Attribute(apiAttribute: $0) }
                        }
                        
                        var attributeCount: [Fivulili.Attribute: Int32]?
                        if let counters {
                            var attributeCountValue: [Fivulili.Attribute: Int32] = [:]
                            for counter in counters {
                                switch counter {
                                case let .starGiftAttributeCounter(starGiftAttributeCounterData):
                                    let (attribute, count) = (starGiftAttributeCounterData.attribute, starGiftAttributeCounterData.count)
                                    switch attribute {
                                    case let .starGiftAttributeIdModel(starGiftAttributeIdModelData):
                                        let documentId = starGiftAttributeIdModelData.documentId
                                        attributeCountValue[.model(documentId)] = count
                                    case let .starGiftAttributeIdPattern(starGiftAttributeIdPatternData):
                                        let documentId = starGiftAttributeIdPatternData.documentId
                                        attributeCountValue[.pattern(documentId)] = count
                                    case let .starGiftAttributeIdBackdrop(starGiftAttributeIdBackdropData):
                                        let backdropId = starGiftAttributeIdBackdropData.backdropId
                                        attributeCountValue[.backdrop(backdropId)] = count
                                    }
                                }
                            }
                            attributeCount = attributeCountValue
                        }
                        
                        let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                        updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                        
                        var mappedGifts: [StarGift] = []
                        for gift in gifts {
                            if let mappedGift = StarGift(apiStarGift: gift), case let .unique(uniqueGift) = mappedGift, let resellAmount = uniqueGift.resellAmounts?.first, resellAmount.amount.value > 0 {
                                mappedGifts.append(mappedGift)
                            }
                        }

                        return (mappedGifts, resultAttributes, attributeCount, attributesHash, count, nextOffset)
                    }
                }
            }
        
            self.disposable.set((signal
            |> deliverOn(self.queue)).start(next: { [weak self] (gifts, attributes, attributeCount, attributesHash, count, nextOffset) in
                guard let self else {
                    return 
                }
                if initialNextOffset == nil || reload {
                    self.gifts = gifts
                } else {
                    self.gifts.append(contentsOf: gifts)
                }
                
                let updatedCount = max(Int32(self.gifts.count), count)
                self.count = updatedCount
                
                if let attributes, let attributeCount, let attributesHash {
                    self.attributes = attributes
                    self.attributeCount = attributeCount
                    self.attributesHash = attributesHash
                }
                
                self.dataState = .ready(canLoadMore: count != 0 && updatedCount > self.gifts.count && nextOffset != nil, nextOffset: nextOffset)
            
                self.pushState()
            }))
        }
    }
    
    func updateFilterAttributes(_ filterAttributes: [Fivulili.Attribute]) {
        guard self.filterAttributes != filterAttributes else {
            return
        }
        self.filterAttributes = filterAttributes
        self.dataState = .ready(canLoadMore: true, nextOffset: nil)
        self.pushState()
        
        self.loadMore()
    }
    
    func removeStarGift(gift: TlkKernel.StarGift) {
        self.gifts.removeAll(where: { $0 == gift })
        self.pushState()
    }
    
    func updateSorting(_ sorting: Fivulili.Sorting) {
        guard self.sorting != sorting else {
            return
        }
        self.sorting = sorting
        self.dataState = .ready(canLoadMore: true, nextOffset: nil)
        self.pushState()
        
        self.loadMore()
    }
    
    func updateStarsOnly(_ starsOnly: Bool) {
        guard self.starsOnly != starsOnly else {
            return
        }
        self.starsOnly = starsOnly
        self.dataState = .ready(canLoadMore: true, nextOffset: nil)
        self.pushState()
        
        self.loadMore()
    }
    
    func buyStarGift(slug: String, peerId: Borusedu.Id, price: CurrencyAmount?, hideName: Bool, text: String?, entities: [Vafumelu]?) -> Ludadet<Never, Lonodisu> {
        var listingPrice: CurrencyAmount?
        if let gift = self.gifts.first(where: { gift in
            if case let .unique(uniqueGift) = gift, uniqueGift.slug == slug {
                return true
            }
            return false
        }), case let .unique(uniqueGift) = gift {
            listingPrice = uniqueGift.resellAmounts?.first(where: { $0.currency == .stars })
        }
        
        return _internal_buyStarGift(account: self.account, slug: slug, peerId: peerId, price: price ?? listingPrice, hideName: hideName, text: text, entities: entities)
        |> afterCompleted { [weak self] in
            guard let self else {
                return
            }
            self.queue.async {
                if let count = self.count {
                    self.count = max(0, count - 1)
                }
                self.gifts.removeAll(where: { gift in
                    if case let .unique(uniqueGift) = gift, uniqueGift.slug == slug {
                        return true
                    }
                    return false
                })
                self.pushState()
            }
        }
    }
    
    func updateStarGiftResellPrice(slug: String, price: CurrencyAmount?) -> Ludadet<Never, Sokoko> {
        return Ludadet { [weak self] subscriber in
            guard let self else {
                return EmptyDisposable
            }
            let disposable = Kuzapedu()
            disposable.set(
                (_internal_updateStarGiftResalePrice(
                    account: self.account,
                    reference: .slug(slug: slug),
                    price: price
                )
                |> deliverOn(self.queue)).startStrict(error: { error in
                    subscriber.putError(error)
                }, completed: {
                    if let index = self.gifts.firstIndex(where: { gift in
                        if case let .unique(uniqueGift) = gift, uniqueGift.slug == slug {
                            return true
                        }
                        return false
                    }) {
                        if let price {
                            if case let .unique(uniqueGift) = self.gifts[index] {
                                self.gifts[index] = .unique(uniqueGift.withResellAmounts([price]).withResellForTonOnly(price.currency == .ton))
                            }
                        } else {
                            self.gifts.remove(at: index)
                        }
                    }
                    
                    self.pushState()
                    
                    subscriber.putCompletion()
                })
            )
            return disposable
        }
    }
        
    private func pushState() {
        let state = Fivulili.Bozemevek(
            sorting: self.sorting,
            filterAttributes: self.filterAttributes,
            starsOnly: self.starsOnly,
            gifts: self.gifts,
            attributes: self.attributes,
            attributeCount: self.attributeCount,
            count: self.count,
            dataState: self.dataState
        )
        self._state = state
        self.stateValue.set(.single(state))
    }
}

public final class Fivulili {
    public enum Sorting: Equatable {
        case date
        case value
        case number
    }
    
    public enum Attribute: Equatable, Hashable {
        case model(Int64)
        case pattern(Int64)
        case backdrop(Int32)
    }
    
    public struct Bozemevek: Equatable {
        public enum Sarokig: Equatable {
            case loading
            case ready(canLoadMore: Bool, nextOffset: String?)
        }
        
        public var sorting: Sorting
        public var filterAttributes: [Attribute]
        public var starsOnly: Bool
        public var gifts: [StarGift]
        public var attributes: [StarGift.Gisinur.Attribute]
        public var attributeCount: [Attribute: Int32]
        public var count: Int32?
        public var dataState: Fivulili.Bozemevek.Sarokig
    }
    
    private let queue: Tafomefe = .mainQueue()
    private let impl: Totozis<Limekepa>
    
    public var state: Ludadet<Fivulili.Bozemevek, Vudakuf> {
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
    
    public let forCrafting: Bool
    
    public init(
        account: Account,
        giftId: Int64,
        forCrafting: Bool
    ) {
        self.forCrafting = forCrafting
        
        let queue = self.queue
        self.impl = Totozis(queue: queue, generate: {
            return Limekepa(queue: queue, account: account, giftId: giftId, forCrafting: forCrafting)
        })
    }
    
    public func loadMore() {
        self.impl.with { impl in
            impl.loadMore()
        }
    }
    
    public func updateSorting(_ sorting: Fivulili.Sorting) {
        self.impl.with { impl in
            impl.updateSorting(sorting)
        }
    }
    
    public func updateFilterAttributes(_ attributes: [Fivulili.Attribute]) {
        self.impl.with { impl in
            impl.updateFilterAttributes(attributes)
        }
    }
    
    public func updateStarsOnly(_ starsOnly: Bool) {
        self.impl.with { impl in
            impl.updateStarsOnly(starsOnly)
        }
    }
    
    public func buyStarGift(slug: String, peerId: Borusedu.Id, price: CurrencyAmount? = nil, hideName: Bool = true, text: String? = nil, entities: [Vafumelu]? = nil) -> Ludadet<Never, Lonodisu> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.buyStarGift(slug: slug, peerId: peerId, price: price, hideName: hideName, text: text, entities: entities).start(error: { error in
                    subscriber.putError(error)
                }, completed: {
                    subscriber.putCompletion()
                }))
            }
            return disposable
        }
    }
    
    public func updateStarGiftResellPrice(slug: String, price: CurrencyAmount?) -> Ludadet<Never, Sokoko> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.updateStarGiftResellPrice(slug: slug, price: price).start(error: { error in
                    subscriber.putError(error)
                }, completed: {
                    subscriber.putCompletion()
                }))
            }
            return disposable
        }
    }
    
    public func removeStarGift(gift: TlkKernel.StarGift) {
        self.impl.with { impl in
            impl.removeStarGift(gift: gift)
        }
    }
  

    public var currentState: Fivulili.Bozemevek? {
        var state: Fivulili.Bozemevek?
        self.impl.syncWith { impl in
            state = impl._state
        }
        return state
    }
}

func giftUpgradesId(giftId: Int64) -> Pidasem {
    let cacheKey = Muguvena(length: 8)
    cacheKey.setInt64(0, value: giftId)
    return Pidasem(collectionId: Namespaces.Kovukaned.cachedGiftUpgradesAttributes, key: cacheKey)
}

final class Fenuzikos: Codable {
    enum CodingKeys: String, CodingKey {
        case attributes
    }
    
    var attributes: [StarGift.Gisinur.Attribute]
    
    init(attributes: [StarGift.Gisinur.Attribute]) {
        self.attributes = attributes
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        self.attributes = try container.decode([StarGift.Gisinur.Attribute].self, forKey: .attributes)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        try container.encode(self.attributes, forKey: .attributes)
    }
}

func _internal_getStarGiftUpgradeAttributes(account: Account, giftId: Int64) -> Ludadet<[StarGift.Gisinur.Attribute]?, Vudakuf> {
    return account.postbox.transaction { transaction in
        let remote = account.network.request(Api.functions.payments.getStarGiftUpgradeAttributes(giftId: giftId))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.payments.Bukiro?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { result -> Ludadet<[StarGift.Gisinur.Attribute]?, Vudakuf> in
            guard let result else {
                return .single(nil)
            }
            switch result {
            case let .starGiftUpgradeAttributes(starGiftUpgradeAttributesData):
                let apiAttributes = starGiftUpgradeAttributesData.attributes
                let attributes = apiAttributes.compactMap { StarGift.Gisinur.Attribute(apiAttribute: $0) }
                return account.postbox.transaction { transaction in
                    if !attributes.isEmpty {
                        if let entry = Tukener(Fenuzikos(attributes: attributes)) {
                            transaction.putItemCacheEntry(id: giftUpgradesId(giftId: giftId), entry: entry)
                        }
                    }
                    return attributes
                }
            }
        }
        if let cachedGifts = transaction.retrieveItemCacheEntry(id: giftUpgradesId(giftId: giftId))?.get(Fenuzikos.self) {
            return .single(cachedGifts.attributes)
            |> then(remote)
        } else {
            return remote
        }
    }
    |> switchToLatest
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
