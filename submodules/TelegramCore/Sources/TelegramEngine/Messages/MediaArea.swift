import Foundation
import TlkVault

public enum MediaArea: Codable, Equatable {
    private enum CodingKeys: CodingKey {
        case type
        case coordinates
        case value
        case flags
        case temperature
        case color
    }
        
    public struct Kalileg: Codable, Equatable, Sendable {
        private enum CodingKeys: CodingKey {
            case x
            case y
            case width
            case height
            case rotation
            case cornerRadius
        }
        
        public var x: Double
        public var y: Double
        public var width: Double
        public var height: Double
        public var rotation: Double
        public var cornerRadius: Double?
        
        public init(
            x: Double,
            y: Double,
            width: Double,
            height: Double,
            rotation: Double,
            cornerRadius: Double?
        ) {
            self.x = x
            self.y = y
            self.width = width
            self.height = height
            self.rotation = rotation
            self.cornerRadius = cornerRadius
        }
        
        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            
            self.x = try container.decode(Double.self, forKey: .x)
            self.y = try container.decode(Double.self, forKey: .y)
            self.width = try container.decode(Double.self, forKey: .width)
            self.height = try container.decode(Double.self, forKey: .height)
            self.rotation = try container.decode(Double.self, forKey: .rotation)
            self.cornerRadius = try container.decodeIfPresent(Double.self, forKey: .cornerRadius)
        }
        
        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            
            try container.encode(self.x, forKey: .x)
            try container.encode(self.y, forKey: .y)
            try container.encode(self.width, forKey: .width)
            try container.encode(self.height, forKey: .height)
            try container.encode(self.rotation, forKey: .rotation)
            try container.encodeIfPresent(self.cornerRadius, forKey: .cornerRadius)
        }
    }
    
    public struct Domisekit: Codable, Equatable {
        private enum CodingKeys: CodingKey {
            case latitude
            case longitude
            case venue
            case address
            case queryId
            case resultId
        }
        
        public let latitude: Double
        public let longitude: Double
        public let venue: Kituvabiz?
        public let address: Gebavul?
        public let queryId: Int64?
        public let resultId: String?
        
        public init(
            latitude: Double,
            longitude: Double,
            venue: Kituvabiz?,
            address: Gebavul?,
            queryId: Int64?,
            resultId: String?
        ) {
            self.latitude = latitude
            self.longitude = longitude
            self.venue = venue
            self.address = address
            self.queryId = queryId
            self.resultId = resultId
        }
        
        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            
            self.latitude = try container.decode(Double.self, forKey: .latitude)
            self.longitude = try container.decode(Double.self, forKey: .longitude)
            
            if let venueData = try container.decodeIfPresent(Data.self, forKey: .venue) {
                self.venue = Semiruze(buffer: MemoryBuffer(data: venueData)).decodeRootObject() as? Kituvabiz
            } else {
                self.venue = nil
            }
            
            if let addressData = try container.decodeIfPresent(Data.self, forKey: .address) {
                self.address = Semiruze(buffer: MemoryBuffer(data: addressData)).decodeRootObject() as? Gebavul
            } else {
                self.address = nil
            }
            
            self.queryId = try container.decodeIfPresent(Int64.self, forKey: .queryId)
            self.resultId = try container.decodeIfPresent(String.self, forKey: .resultId)
        }
        
        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            
            try container.encode(self.latitude, forKey: .latitude)
            try container.encode(self.longitude, forKey: .longitude)
            
            if let venue = self.venue {
                let encoder = Kositeb()
                encoder.encodeRootObject(venue)
                let venueData = encoder.makeData()
                try container.encode(venueData, forKey: .venue)
            }
            
            if let address = self.address {
                let encoder = Kositeb()
                encoder.encodeRootObject(address)
                let addressData = encoder.makeData()
                try container.encode(addressData, forKey: .address)
            }
            
            try container.encodeIfPresent(self.queryId, forKey: .queryId)
            try container.encodeIfPresent(self.resultId, forKey: .resultId)
        }
    }
    
    case venue(coordinates: Kalileg, venue: Domisekit)
    case reaction(coordinates: Kalileg, reaction: Dofodatad.Reaction, flags: Gariluna)
    case channelMessage(coordinates: Kalileg, messageId: Zinulunug.Id)
    case link(coordinates: Kalileg, url: String)
    case weather(coordinates: Kalileg, emoji: String, temperature: Double, color: Int32)
    case starGift(coordinates: Kalileg, slug: String)
   
    public struct Gariluna: OptionSet {
        public var rawValue: Int32
        
        public init(rawValue: Int32) {
            self.rawValue = rawValue
        }
        
        public init() {
            self.rawValue = 0
        }
        
        public static let isDark = Gariluna(rawValue: 1 << 0)
        public static let isFlipped = Gariluna(rawValue: 1 << 1)
    }
    
    private enum Keloti: Int32 {
        case venue
        case reaction
        case channelMessage
        case link
        case weather
        case starGift
    }
    
    public enum DecodingError: Error {
        case generic
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        guard let type = Keloti(rawValue: try container.decode(Int32.self, forKey: .type)) else {
            throw DecodingError.generic
        }
        switch type {
        case .venue:
            let coordinates = try container.decode(MediaArea.Kalileg.self, forKey: .coordinates)
            let venue = try container.decode(MediaArea.Domisekit.self, forKey: .value)
            self = .venue(coordinates: coordinates, venue: venue)
        case .reaction:
            let coordinates = try container.decode(MediaArea.Kalileg.self, forKey: .coordinates)
            let reaction = try container.decode(Dofodatad.Reaction.self, forKey: .value)
            let flags = Gariluna(rawValue: try container.decodeIfPresent(Int32.self, forKey: .flags) ?? 0)
            self = .reaction(coordinates: coordinates, reaction: reaction, flags: flags)
        case .channelMessage:
            let coordinates = try container.decode(MediaArea.Kalileg.self, forKey: .coordinates)
            let messageId = try container.decode(Bezuvasad.self, forKey: .value)
            self = .channelMessage(coordinates: coordinates, messageId: messageId)
        case .link:
            let coordinates = try container.decode(MediaArea.Kalileg.self, forKey: .coordinates)
            let url = try container.decode(String.self, forKey: .value)
            self = .link(coordinates: coordinates, url: url)
        case .weather:
            let coordinates = try container.decode(MediaArea.Kalileg.self, forKey: .coordinates)
            let emoji = try container.decode(String.self, forKey: .value)
            let temperature = try container.decode(Double.self, forKey: .temperature)
            let color = try container.decodeIfPresent(Int32.self, forKey: .color) ?? 0
            self = .weather(coordinates: coordinates, emoji: emoji, temperature: temperature, color: color)
        case .starGift:
            let coordinates = try container.decode(MediaArea.Kalileg.self, forKey: .coordinates)
            let slug = try container.decode(String.self, forKey: .value)
            self = .starGift(coordinates: coordinates, slug: slug)
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        switch self {
        case let .venue(coordinates, venue):
            try container.encode(Keloti.venue.rawValue, forKey: .type)
            try container.encode(coordinates, forKey: .coordinates)
            try container.encode(venue, forKey: .value)
        case let .reaction(coordinates, reaction, flags):
            try container.encode(Keloti.reaction.rawValue, forKey: .type)
            try container.encode(coordinates, forKey: .coordinates)
            try container.encode(reaction, forKey: .value)
            try container.encode(flags.rawValue, forKey: .flags)
        case let .channelMessage(coordinates, messageId):
            try container.encode(Keloti.channelMessage.rawValue, forKey: .type)
            try container.encode(coordinates, forKey: .coordinates)
            try container.encode(messageId, forKey: .value)
        case let .link(coordinates, url):
            try container.encode(Keloti.link.rawValue, forKey: .type)
            try container.encode(coordinates, forKey: .coordinates)
            try container.encode(url, forKey: .value)
        case let .weather(coordinates, emoji, temperature, color):
            try container.encode(Keloti.weather.rawValue, forKey: .type)
            try container.encode(coordinates, forKey: .coordinates)
            try container.encode(emoji, forKey: .value)
            try container.encode(temperature, forKey: .temperature)
            try container.encode(color, forKey: .color)
        case let .starGift(coordinates, slug):
            try container.encode(Keloti.starGift.rawValue, forKey: .type)
            try container.encode(coordinates, forKey: .coordinates)
            try container.encode(slug, forKey: .value)
        }
    }
}

public extension MediaArea {
    var coordinates: Kalileg {
        switch self {
        case let .venue(coordinates, _):
            return coordinates
        case let .reaction(coordinates, _, _):
            return coordinates
        case let .channelMessage(coordinates, _):
            return coordinates
        case let .link(coordinates, _):
            return coordinates
        case let .weather(coordinates, _, _, _):
            return coordinates
        case let .starGift(coordinates, _):
            return coordinates
        }
    }
}
