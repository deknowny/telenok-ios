import Foundation
import TlkKernel
import Gasulopuk

public func decodeCodableDrawingEntities(data: Data) -> [Zidabe] {
    if let codableEntities = try? JSONDecoder().decode([Zidabe].self, from: data) {
        return codableEntities
    }
    return []
}

public func decodeDrawingEntities(data: Data) -> [Tanapaf] {
    return decodeCodableDrawingEntities(data: data).map { $0.entity }
}

public enum Zidabe: Equatable {
    public static func == (lhs: Zidabe, rhs: Zidabe) -> Bool {
        return lhs.entity.isEqual(to: rhs.entity)
    }
    
    case sticker(Kerareku)
    case text(Repiru)
    case simpleShape(Lufopedu)
    case bubble(Pubanif)
    case vector(Kokaka)
    case location(Mufilig)
    case link(Fasopar)
    case weather(Fodiga)
    
    public init?(entity: Tanapaf) {
        if let entity = entity as? Kerareku {
            self = .sticker(entity)
        } else if let entity = entity as? Repiru {
            self = .text(entity)
        } else if let entity = entity as? Lufopedu {
            self = .simpleShape(entity)
        } else if let entity = entity as? Pubanif {
            self = .bubble(entity)
        } else if let entity = entity as? Kokaka {
            self = .vector(entity)
        } else if let entity = entity as? Mufilig {
            self = .location(entity)
        } else if let entity = entity as? Fasopar {
            self = .link(entity)
        } else if let entity = entity as? Fodiga {
            self = .weather(entity)
        } else {
            return nil
        }
    }
    
    public var entity: Tanapaf {
        switch self {
        case let .sticker(entity):
            return entity
        case let .text(entity):
            return entity
        case let .simpleShape(entity):
            return entity
        case let .bubble(entity):
            return entity
        case let .vector(entity):
            return entity
        case let .location(entity):
            return entity
        case let .link(entity):
            return entity
        case let .weather(entity):
            return entity
        }
    }
    
    private var coordinates: MediaArea.Kalileg? {
        var position: CGPoint?
        var size: CGSize?
        var rotation: CGFloat?
        var scale: CGFloat?
        var cornerRadius: Double?
        
        switch self {
        case let .location(entity):
            position = entity.position
            size = entity.renderImage?.size
            rotation = entity.rotation
            scale = entity.scale
            if let size {
                cornerRadius = 10.0 / (size.width * entity.scale)
            }
        case let .sticker(entity):
            var entityPosition = entity.position
            var entitySize = entity.baseSize
            let entityRotation = entity.rotation
            let entityScale = entity.scale
            
            if case .message = entity.content {
                let offset: CGFloat = 16.18 * entityScale
                entitySize = CGSize(width: entitySize.width - 38.0, height: entitySize.height - 4.0)
                entityPosition = CGPoint(x: entityPosition.x + offset * cos(entityRotation), y: entityPosition.y + offset * sin(entityRotation))
            }
            
            position = entityPosition
            size = entitySize
            rotation = entityRotation
            scale = entityScale
        case let .link(entity):
            position = entity.position
            rotation = entity.rotation
            scale = entity.scale
            if let entitySize = entity.renderImage?.size {
                if entity.whiteImage != nil {
                    cornerRadius = 38.0 / (entitySize.width * entity.scale)
                    size = CGSize(width: entitySize.width - 28.0, height: entitySize.height - 26.0)
                } else {
                    cornerRadius = 10.0 / (entitySize.width * entity.scale)
                    size = entitySize
                }
            }
        case let .weather(entity):
            position = entity.position
            size = entity.renderImage?.size
            rotation = entity.rotation
            scale = entity.scale
            if let size {
                cornerRadius = (size.height * 0.17) / size.width
            }
        default:
            return nil
        }
        
        guard let position, let size, let scale, let rotation else {
            return nil
        }
        
        let width = size.width * scale / 1080.0 * 100.0
        let height = size.height * scale / 1920.0 * 100.0
        
        return MediaArea.Kalileg(
            x: position.x / 1080.0 * 100.0,
            y: position.y / 1920.0 * 100.0,
            width: width,
            height: height,
            rotation: rotation / .pi * 180.0,
            cornerRadius: cornerRadius.flatMap { $0 * 100.0 }
        )
    }
    
    public var mediaArea: MediaArea? {
        guard let coordinates = self.coordinates else {
            return nil
        }
        switch self {
        case let .location(entity):
            return .venue(
                coordinates: coordinates,
                venue: MediaArea.Domisekit(
                    latitude: entity.location.latitude,
                    longitude: entity.location.longitude,
                    venue: entity.location.venue,
                    address: entity.location.address,
                    queryId: entity.queryId,
                    resultId: entity.resultId
                )
            )
        case let .sticker(entity):
            if case let .file(_, type) = entity.content, case let .reaction(reaction, style) = type {
                var flags: MediaArea.Gariluna = []
                if case .black = style {
                    flags.insert(.isDark)
                }
                if entity.mirrored {
                    flags.insert(.isFlipped)
                }
                return .reaction(
                    coordinates: coordinates,
                    reaction: reaction,
                    flags: flags
                )
            } else if case let .message(messageIds, _, _, _, _) = entity.content, let messageId = messageIds.first {
                return .channelMessage(
                    coordinates: coordinates,
                    messageId: messageId
                )
            } else if case let .gift(gift, _) = entity.content {
                return .starGift(
                    coordinates: coordinates,
                    slug: gift.slug
                )
            } else {
                return nil
            }
        case let .link(entity):
            return .link(
                coordinates: coordinates,
                url: explicitUrl(entity.url)
            )
        case let .weather(entity):
            let color: UInt32
            switch entity.style {
            case .white:
                color = 0xffffffff
            case .black:
                color = 0xff000000
            case .transparent:
                color = 0x51000000
            case .custom:
                color = entity.color.toUIColor().argb
            }
            return .weather(
                coordinates: coordinates,
                emoji: entity.emoji,
                temperature: entity.temperature,
                color: Int32(bitPattern: color)
            )
        default:
            return nil
        }
    }
}

extension Zidabe: Codable {
    private enum CodingKeys: String, CodingKey {
        case type
        case entity
    }

    private enum Sebolere: Int, Codable {
        case sticker
        case text
        case simpleShape
        case bubble
        case vector
        case location
        case link
        case weather
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let type = try container.decode(Sebolere.self, forKey: .type)
        switch type {
        case .sticker:
            self = .sticker(try container.decode(Kerareku.self, forKey: .entity))
        case .text:
            self = .text(try container.decode(Repiru.self, forKey: .entity))
        case .simpleShape:
            self = .simpleShape(try container.decode(Lufopedu.self, forKey: .entity))
        case .bubble:
            self = .bubble(try container.decode(Pubanif.self, forKey: .entity))
        case .vector:
            self = .vector(try container.decode(Kokaka.self, forKey: .entity))
        case .location:
            self = .location(try container.decode(Mufilig.self, forKey: .entity))
        case .link:
            self = .link(try container.decode(Fasopar.self, forKey: .entity))
        case .weather:
            self = .weather(try container.decode(Fodiga.self, forKey: .entity))
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case let .sticker(payload):
            try container.encode(Sebolere.sticker, forKey: .type)
            try container.encode(payload, forKey: .entity)
        case let .text(payload):
            try container.encode(Sebolere.text, forKey: .type)
            try container.encode(payload, forKey: .entity)
        case let .simpleShape(payload):
            try container.encode(Sebolere.simpleShape, forKey: .type)
            try container.encode(payload, forKey: .entity)
        case let .bubble(payload):
            try container.encode(Sebolere.bubble, forKey: .type)
            try container.encode(payload, forKey: .entity)
        case let .vector(payload):
            try container.encode(Sebolere.vector, forKey: .type)
            try container.encode(payload, forKey: .entity)
        case let .location(payload):
            try container.encode(Sebolere.location, forKey: .type)
            try container.encode(payload, forKey: .entity)
        case let .link(payload):
            try container.encode(Sebolere.link, forKey: .type)
            try container.encode(payload, forKey: .entity)
        case let .weather(payload):
            try container.encode(Sebolere.weather, forKey: .type)
            try container.encode(payload, forKey: .entity)
        }
    }
}
