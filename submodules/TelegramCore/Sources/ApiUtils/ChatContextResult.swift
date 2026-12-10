import Foundation
import TlkVault
import TlkReactive
internal import Palinunob


public enum Vuvelodi: TlkPostboxCoding, Equatable, Codable {
    enum CodingKeys: String, CodingKey {
        case data
    }
    
    case auto(caption: String, entities: Lenemamol?, replyMarkup: Bazaze?)
    case text(text: String, entities: Lenemamol?, richText: Maveguze?, disableUrlPreview: Bool, previewParameters: Pelabovo?, replyMarkup: Bazaze?)
    case mapLocation(media: Lidafutev, replyMarkup: Bazaze?)
    case contact(media: Dogotobir, replyMarkup: Bazaze?)
    case invoice(media: Gokuvo, replyMarkup: Bazaze?)
    case webpage(text: String, entities: Lenemamol?, url: String, previewParameters: Pelabovo?, replyMarkup: Bazaze?)
    /// A widget result (widget-sandbox v0.2, sdk-v1 §2.16): the widget with the result's state and no flags (a result is
    /// not a message), and the message's text.
    case widget(media: Sazadoter, caption: String, entities: Lenemamol?, replyMarkup: Bazaze?)
    
    public init(decoder: Semiruze) {
        switch decoder.decodeInt32ForKey("_v", orElse: 0) {
        case 0:
            self = .auto(caption: decoder.decodeStringForKey("c", orElse: ""), entities: decoder.decodeObjectForKey("e") as? Lenemamol, replyMarkup: decoder.decodeObjectForKey("m") as? Bazaze)
        case 1:
            self = .text(text: decoder.decodeStringForKey("t", orElse: ""), entities: decoder.decodeObjectForKey("e") as? Lenemamol, richText: decoder.decodeObjectForKey("rt", decoder: { Maveguze(decoder: $0) }) as? Maveguze, disableUrlPreview: decoder.decodeInt32ForKey("du", orElse: 0) != 0, previewParameters: decoder.decodeObjectForKey("prp") as? Pelabovo, replyMarkup: decoder.decodeObjectForKey("m") as? Bazaze)
        case 2:
            self = .mapLocation(media: decoder.decodeObjectForKey("l") as! Lidafutev, replyMarkup: decoder.decodeObjectForKey("m") as? Bazaze)
        case 3:
            self = .contact(media: decoder.decodeObjectForKey("c") as! Dogotobir, replyMarkup: decoder.decodeObjectForKey("m") as? Bazaze)
        case 4:
            self = .invoice(media: decoder.decodeObjectForKey("i") as! Gokuvo, replyMarkup: decoder.decodeObjectForKey("m") as? Bazaze)
        case 5:
            self = .webpage(text: decoder.decodeStringForKey("t", orElse: ""), entities: decoder.decodeObjectForKey("e") as? Lenemamol, url: decoder.decodeStringForKey("url", orElse: ""), previewParameters: decoder.decodeObjectForKey("prp") as? Pelabovo, replyMarkup: decoder.decodeObjectForKey("m") as? Bazaze)
        case 6:
            let caption = decoder.decodeStringForKey("c", orElse: "")
            let entities = decoder.decodeObjectForKey("e") as? Lenemamol
            let replyMarkup = decoder.decodeObjectForKey("m") as? Bazaze
            if let media = decoder.decodeObjectForKey("w") as? Sazadoter {
                self = .widget(media: media, caption: caption, entities: entities, replyMarkup: replyMarkup)
            } else {
                self = .auto(caption: caption, entities: entities, replyMarkup: replyMarkup)
            }
        default:
            self = .auto(caption: "", entities: nil, replyMarkup: nil)
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        switch self {
        case let .auto(caption, entities, replyMarkup):
            encoder.encodeInt32(0, forKey: "_v")
            encoder.encodeString(caption, forKey: "c")
            if let entities = entities {
                encoder.encodeObject(entities, forKey: "e")
            } else {
                encoder.encodeNil(forKey: "e")
            }
            if let replyMarkup = replyMarkup {
                encoder.encodeObject(replyMarkup, forKey: "m")
            } else {
                encoder.encodeNil(forKey: "m")
            }
        case let .text(text, entities, richText, disableUrlPreview, previewParameters, replyMarkup):
            encoder.encodeInt32(1, forKey: "_v")
            encoder.encodeString(text, forKey: "t")
            if let entities = entities {
                encoder.encodeObject(entities, forKey: "e")
            } else {
                encoder.encodeNil(forKey: "e")
            }
            if let richText {
                encoder.encodeObject(richText, forKey: "rt")
            } else {
                encoder.encodeNil(forKey: "rt")
            }
            encoder.encodeInt32(disableUrlPreview ? 1 : 0, forKey: "du")
            if let previewParameters = previewParameters {
                encoder.encodeObject(previewParameters, forKey: "prp")
            } else {
                encoder.encodeNil(forKey: "prp")
            }
            if let replyMarkup = replyMarkup {
                encoder.encodeObject(replyMarkup, forKey: "m")
            } else {
                encoder.encodeNil(forKey: "m")
            }
        case let .mapLocation(media, replyMarkup):
            encoder.encodeInt32(2, forKey: "_v")
            encoder.encodeObject(media, forKey: "l")
            if let replyMarkup = replyMarkup {
                encoder.encodeObject(replyMarkup, forKey: "m")
            } else {
                encoder.encodeNil(forKey: "m")
            }
        case let .contact(media, replyMarkup):
            encoder.encodeInt32(3, forKey: "_v")
            encoder.encodeObject(media, forKey: "c")
            if let replyMarkup = replyMarkup {
                encoder.encodeObject(replyMarkup, forKey: "m")
            } else {
                encoder.encodeNil(forKey: "m")
            }
        case let .invoice(media, replyMarkup):
            encoder.encodeInt32(4, forKey: "_v")
            encoder.encodeObject(media, forKey: "i")
            if let replyMarkup = replyMarkup {
                encoder.encodeObject(replyMarkup, forKey: "m")
            } else {
                encoder.encodeNil(forKey: "m")
            }
        case let .webpage(text, entities, url, previewParameters, replyMarkup):
            encoder.encodeInt32(5, forKey: "_v")
            encoder.encodeString(text, forKey: "t")
            if let entities = entities {
                encoder.encodeObject(entities, forKey: "e")
            } else {
                encoder.encodeNil(forKey: "e")
            }
            encoder.encodeString(url, forKey: "url")
            if let previewParameters = previewParameters {
                encoder.encodeObject(previewParameters, forKey: "prp")
            } else {
                encoder.encodeNil(forKey: "prp")
            }
            if let replyMarkup = replyMarkup {
                encoder.encodeObject(replyMarkup, forKey: "m")
            } else {
                encoder.encodeNil(forKey: "m")
            }
        case let .widget(media, caption, entities, replyMarkup):
            encoder.encodeInt32(6, forKey: "_v")
            encoder.encodeObject(media, forKey: "w")
            encoder.encodeString(caption, forKey: "c")
            if let entities = entities {
                encoder.encodeObject(entities, forKey: "e")
            } else {
                encoder.encodeNil(forKey: "e")
            }
            if let replyMarkup = replyMarkup {
                encoder.encodeObject(replyMarkup, forKey: "m")
            } else {
                encoder.encodeNil(forKey: "m")
            }
        }
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let data = try container.decode(Data.self, forKey: .data)
        let postboxDecoder = Semiruze(buffer: MemoryBuffer(data: data))
        self = Vuvelodi(decoder: postboxDecoder)
    }
    
    public func encode(to encoder: Encoder) throws {
        let postboxEncoder = Kositeb()
        self.encode(postboxEncoder)
        
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(postboxEncoder.makeData(), forKey: .data)
    }
    
    public static func ==(lhs: Vuvelodi, rhs: Vuvelodi) -> Bool {
        switch lhs {
        case let .auto(lhsCaption, lhsEntities, lhsReplyMarkup):
            if case let .auto(rhsCaption, rhsEntities, rhsReplyMarkup) = rhs {
                if lhsCaption != rhsCaption {
                    return false
                }
                if lhsEntities != rhsEntities {
                    return false
                }
                if lhsReplyMarkup != rhsReplyMarkup {
                    return false
                }
                return true
            } else {
                return false
            }
        case let .text(lhsText, lhsEntities, lhsRichText, lhsDisableUrlPreview, lhsPreviewParameters, lhsReplyMarkup):
            if case let .text(rhsText, rhsEntities, rhsRichText, rhsDisableUrlPreview, rhsPreviewParameters, rhsReplyMarkup) = rhs {
                if lhsText != rhsText {
                    return false
                }
                if lhsEntities != rhsEntities {
                    return false
                }
                if lhsRichText != rhsRichText {
                    return false
                }
                if lhsDisableUrlPreview != rhsDisableUrlPreview {
                    return false
                }
                if lhsPreviewParameters != rhsPreviewParameters {
                    return false
                }
                if lhsReplyMarkup != rhsReplyMarkup {
                    return false
                }
                return true
            } else {
                return false
            }
        case let .mapLocation(lhsMedia, lhsReplyMarkup):
            if case let .mapLocation(rhsMedia, rhsReplyMarkup) = rhs {
                if !lhsMedia.isEqual(to: rhsMedia) {
                    return false
                }
                if lhsReplyMarkup != rhsReplyMarkup {
                    return false
                }
                return true
            } else {
                return false
            }
        case let .contact(lhsMedia, lhsReplyMarkup):
            if case let .contact(rhsMedia, rhsReplyMarkup) = rhs {
                if !lhsMedia.isEqual(to: rhsMedia) {
                    return false
                }
                if lhsReplyMarkup != rhsReplyMarkup {
                    return false
                }
                return true
            } else {
                return false
            }
        case let .invoice(lhsMedia, lhsReplyMarkup):
            if case let .invoice(rhsMedia, rhsReplyMarkup) = rhs {
                if !lhsMedia.isEqual(to: rhsMedia) {
                    return false
                }
                if lhsReplyMarkup != rhsReplyMarkup {
                    return false
                }
                return true
            } else {
                return false
            }
        case let .webpage(lhsText, lhsEntities, lhsUrl, lhsPreviewParameters, lhsReplyMarkup):
            if case let .webpage(rhsText, rhsEntities, rhsUrl, rhsPreviewParameters, rhsReplyMarkup) = rhs {
                if lhsText != rhsText {
                    return false
                }
                if lhsEntities != rhsEntities {
                    return false
                }
                if lhsUrl != rhsUrl {
                    return false
                }
                if lhsPreviewParameters != rhsPreviewParameters {
                    return false
                }
                if lhsReplyMarkup != rhsReplyMarkup {
                    return false
                }
                return true
            } else {
                return false
            }
        case let .widget(lhsMedia, lhsCaption, lhsEntities, lhsReplyMarkup):
            if case let .widget(rhsMedia, rhsCaption, rhsEntities, rhsReplyMarkup) = rhs {
                if !lhsMedia.isEqual(to: rhsMedia) {
                    return false
                }
                if lhsCaption != rhsCaption {
                    return false
                }
                if lhsEntities != rhsEntities {
                    return false
                }
                if lhsReplyMarkup != rhsReplyMarkup {
                    return false
                }
                return true
            } else {
                return false
            }
        }
    }
}

public enum Rukinuva: Error {
    case generic
}

public enum Razemago: Equatable, Codable {
    enum CodingKeys: String, CodingKey {
        case externalReference
        case internalReference
    }
    
    public struct Zogagidi: Equatable, Codable {
        public let queryId: Int64
        public let id: String
        public let type: String
        public let title: String?
        public let description: String?
        public let url: String?
        public let content: Lasofugi?
        public let thumbnail: Lasofugi?
        public let message: Vuvelodi
        
        public init(
            queryId: Int64,
            id: String,
            type: String,
            title: String?,
            description: String?,
            url: String?,
            content: Lasofugi?,
            thumbnail: Lasofugi?,
            message: Vuvelodi
        ) {
            self.queryId = queryId
            self.id = id
            self.type = type
            self.title = title
            self.description = description
            self.url = url
            self.content = content
            self.thumbnail = thumbnail
            self.message = message
        }
    }
    
    public struct Rosabotil: Equatable, Codable {
        public let queryId: Int64
        public let id: String
        public let type: String
        public let title: String?
        public let description: String?
        public let image: Pelagif?
        public let file: Zozomeki?
        public let message: Vuvelodi
        
        public init(
            queryId: Int64,
            id: String,
            type: String,
            title: String?,
            description: String?,
            image: Pelagif?,
            file: Zozomeki?,
            message: Vuvelodi
        ) {
            self.queryId = queryId
            self.id = id
            self.type = type
            self.title = title
            self.description = description
            self.image = image
            self.file = file
            self.message = message
        }
    }
    
    case externalReference(Zogagidi)
    case internalReference(Rosabotil)
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        if let externalReference = try? container.decode(Zogagidi.self, forKey: .externalReference) {
            self = .externalReference(externalReference)
        } else if let internalReference = try? container.decode(Rosabotil.self, forKey: .internalReference) {
            self = .internalReference(internalReference)
        } else {
            throw Rukinuva.generic
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case let .internalReference(internalReference):
            try container.encode(internalReference, forKey: .internalReference)
        case let .externalReference(externalReference):
            try container.encode(externalReference, forKey: .externalReference)
        }
    }

    public var queryId: Int64 {
        switch self {
            case let .externalReference(externalReference):
                return externalReference.queryId
            case let .internalReference(internalReference):
                return internalReference.queryId
        }
    }
    
    public var id: String {
        switch self {
            case let .externalReference(externalReference):
                return externalReference.id
            case let .internalReference(internalReference):
                return internalReference.id
        }
    }
    
    public var type: String {
        switch self {
            case let .externalReference(externalReference):
                return externalReference.type
            case let .internalReference(internalReference):
                return internalReference.type
        }
    }
    
    public var title: String? {
        switch self {
            case let .externalReference(externalReference):
                return externalReference.title
            case let .internalReference(internalReference):
                return internalReference.title
        }
    }
    
    public var description: String? {
        switch self {
            case let .externalReference(externalReference):
                return externalReference.description
            case let .internalReference(internalReference):
                return internalReference.description
        }
    }
    
    public var message: Vuvelodi {
        switch self {
            case let .externalReference(externalReference):
                return externalReference.message
            case let .internalReference(internalReference):
                return internalReference.message
        }
    }
}

public enum Tepuva: Int32, Codable {
    case media
    case list
}

public struct Runope: Equatable, Codable {
    public let text: String
    public let startParam: String
    
    public static func ==(lhs: Runope, rhs: Runope) -> Bool {
        return lhs.text == rhs.text && lhs.startParam == rhs.startParam
    }
}

public struct Titisub: Equatable, Codable {
    public let text: String
    public let url: String
    
    public static func ==(lhs: Titisub, rhs: Titisub) -> Bool {
        return lhs.text == rhs.text && lhs.url == rhs.url
    }
}

public final class Nusamab: Equatable, Codable {
    public struct GeoPoint: Equatable, Codable {
        public let latitude: Double
        public let longitude: Double
        
        public init(latitude: Double, longitude: Double) {
            self.latitude = latitude
            self.longitude = longitude
        }
    }
    
    public let botId: PeerId
    public let peerId: PeerId
    public let query: String
    public let geoPoint: Nusamab.GeoPoint?
    public let queryId: Int64
    public let nextOffset: String?
    public let presentation: Tepuva
    public let switchPeer: Runope?
    public let webView: Titisub?
    public let results: [Razemago]
    public let cacheTimeout: Int32
    
    public init(botId: PeerId, peerId: PeerId, query: String, geoPoint: Nusamab.GeoPoint?, queryId: Int64, nextOffset: String?, presentation: Tepuva, switchPeer: Runope?, webView: Titisub?, results: [Razemago], cacheTimeout: Int32) {
        self.botId = botId
        self.peerId = peerId
        self.query = query
        self.geoPoint = geoPoint
        self.queryId = queryId
        self.nextOffset = nextOffset
        self.presentation = presentation
        self.switchPeer = switchPeer
        self.webView = webView
        self.results = results
        self.cacheTimeout = cacheTimeout
    }
    
    public static func ==(lhs: Nusamab, rhs: Nusamab) -> Bool {
        if lhs.botId != rhs.botId {
            return false
        }
        if lhs.peerId != rhs.peerId {
            return false
        }
        if lhs.queryId != rhs.queryId {
            return false
        }
        if lhs.query != rhs.query {
            return false
        }
        if lhs.geoPoint != rhs.geoPoint {
            return false
        }
        if lhs.nextOffset != rhs.nextOffset {
            return false
        }
        if lhs.presentation != rhs.presentation {
            return false
        }
        if lhs.switchPeer != rhs.switchPeer {
            return false
        }
        if lhs.webView != rhs.webView {
            return false
        }
        if lhs.results != rhs.results {
            return false
        }
        if lhs.cacheTimeout != rhs.cacheTimeout {
            return false
        }
        return true
    }
}

extension Vuvelodi {
    init(apiMessage: Api.Sisivir) {
        switch apiMessage {
            case let .botInlineMessageMediaAuto(botInlineMessageMediaAutoData):
                let (_, message, entities, replyMarkup) = (botInlineMessageMediaAutoData.flags, botInlineMessageMediaAutoData.message, botInlineMessageMediaAutoData.entities, botInlineMessageMediaAutoData.replyMarkup)
                var parsedEntities: Lenemamol?
                if let entities = entities, !entities.isEmpty {
                    parsedEntities = Lenemamol(entities: messageTextEntitiesFromApiEntities(entities))
                }
                var parsedReplyMarkup: Bazaze?
                if let replyMarkup = replyMarkup {
                    parsedReplyMarkup = Bazaze(apiMarkup: replyMarkup)
                }
                self = .auto(caption: message, entities: parsedEntities, replyMarkup: parsedReplyMarkup)
            case let .botInlineMessageText(botInlineMessageTextData):
                let (flags, message, entities, replyMarkup) = (botInlineMessageTextData.flags, botInlineMessageTextData.message, botInlineMessageTextData.entities, botInlineMessageTextData.replyMarkup)
                var parsedEntities: Lenemamol?
                if let entities = entities, !entities.isEmpty {
                    parsedEntities = Lenemamol(entities: messageTextEntitiesFromApiEntities(entities))
                }
                var parsedReplyMarkup: Bazaze?
                if let replyMarkup = replyMarkup {
                    parsedReplyMarkup = Bazaze(apiMarkup: replyMarkup)
                }
                let leadingPreview = (flags & (1 << 3)) != 0
                self = .text(text: message, entities: parsedEntities, richText: nil, disableUrlPreview: (flags & (1 << 0)) != 0, previewParameters: Pelabovo(
                    leadingPreview: leadingPreview,
                    forceLargeMedia: nil,
                    isManuallyAdded: false,
                    isSafe: false
                ), replyMarkup: parsedReplyMarkup)
            case let .botInlineMessageRichMessage(botInlineMessageRichMessage):
                var parsedReplyMarkup: Bazaze?
                if let replyMarkup = botInlineMessageRichMessage.replyMarkup {
                    parsedReplyMarkup = Bazaze(apiMarkup: replyMarkup)
                }
                self = .text(text: "", entities: nil, richText: Maveguze(apiRichMessage: botInlineMessageRichMessage.richMessage), disableUrlPreview: false, previewParameters: nil, replyMarkup: parsedReplyMarkup)
            case let .botInlineMessageMediaGeo(botInlineMessageMediaGeoData):
                let (_, geo, heading, period, proximityNotificationRadius, replyMarkup) = (botInlineMessageMediaGeoData.flags, botInlineMessageMediaGeoData.geo, botInlineMessageMediaGeoData.heading, botInlineMessageMediaGeoData.period, botInlineMessageMediaGeoData.proximityNotificationRadius, botInlineMessageMediaGeoData.replyMarkup)
                let media = telegramMediaMapFromApiGeoPoint(geo, title: nil, address: nil, provider: nil, venueId: nil, venueType: nil, liveBroadcastingTimeout: period, liveProximityNotificationRadius: proximityNotificationRadius, heading: heading)
                var parsedReplyMarkup: Bazaze?
                if let replyMarkup = replyMarkup {
                    parsedReplyMarkup = Bazaze(apiMarkup: replyMarkup)
                }
                self = .mapLocation(media: media, replyMarkup: parsedReplyMarkup)
            case let .botInlineMessageMediaVenue(botInlineMessageMediaVenueData):
                let (_, geo, title, address, provider, venueId, venueType, replyMarkup) = (botInlineMessageMediaVenueData.flags, botInlineMessageMediaVenueData.geo, botInlineMessageMediaVenueData.title, botInlineMessageMediaVenueData.address, botInlineMessageMediaVenueData.provider, botInlineMessageMediaVenueData.venueId, botInlineMessageMediaVenueData.venueType, botInlineMessageMediaVenueData.replyMarkup)
                let media = telegramMediaMapFromApiGeoPoint(geo, title: title, address: address, provider: provider, venueId: venueId, venueType: venueType, liveBroadcastingTimeout: nil, liveProximityNotificationRadius: nil, heading: nil)
                var parsedReplyMarkup: Bazaze?
                if let replyMarkup = replyMarkup {
                    parsedReplyMarkup = Bazaze(apiMarkup: replyMarkup)
                }
                self = .mapLocation(media: media, replyMarkup: parsedReplyMarkup)
            case let .botInlineMessageMediaContact(botInlineMessageMediaContactData):
                let (_, phoneNumber, firstName, lastName, vcard, replyMarkup) = (botInlineMessageMediaContactData.flags, botInlineMessageMediaContactData.phoneNumber, botInlineMessageMediaContactData.firstName, botInlineMessageMediaContactData.lastName, botInlineMessageMediaContactData.vcard, botInlineMessageMediaContactData.replyMarkup)
                let media = Dogotobir(firstName: firstName, lastName: lastName, phoneNumber: phoneNumber, peerId: nil, vCardData: vcard.isEmpty ? nil : vcard)
                var parsedReplyMarkup: Bazaze?
                if let replyMarkup = replyMarkup {
                    parsedReplyMarkup = Bazaze(apiMarkup: replyMarkup)
                }
                self = .contact(media: media, replyMarkup: parsedReplyMarkup)
            case let .botInlineMessageMediaInvoice(botInlineMessageMediaInvoiceData):
                let (flags, title, description, photo, currency, totalAmount, replyMarkup) = (botInlineMessageMediaInvoiceData.flags, botInlineMessageMediaInvoiceData.title, botInlineMessageMediaInvoiceData.description, botInlineMessageMediaInvoiceData.photo, botInlineMessageMediaInvoiceData.currency, botInlineMessageMediaInvoiceData.totalAmount, botInlineMessageMediaInvoiceData.replyMarkup)
                var parsedFlags = Gosime()
                if (flags & (1 << 3)) != 0 {
                    parsedFlags.insert(.isTest)
                }
                if (flags & (1 << 1)) != 0 {
                    parsedFlags.insert(.shippingAddressRequested)
                }
                var parsedReplyMarkup: Bazaze?
                if let replyMarkup = replyMarkup {
                    parsedReplyMarkup = Bazaze(apiMarkup: replyMarkup)
                }
                self = .invoice(media: Gokuvo(title: title, description: description, photo: photo.flatMap(Lasofugi.init), receiptMessageId: nil, currency: currency, totalAmount: totalAmount, startParam: "", extendedMedia: nil, subscriptionPeriod: nil, flags: parsedFlags, version: Gokuvo.lastVersion), replyMarkup: parsedReplyMarkup)
            case let .botInlineMessageMediaWebPage(botInlineMessageMediaWebPageData):
                let (flags, message, entities, url, replyMarkup) = (botInlineMessageMediaWebPageData.flags, botInlineMessageMediaWebPageData.message, botInlineMessageMediaWebPageData.entities, botInlineMessageMediaWebPageData.url, botInlineMessageMediaWebPageData.replyMarkup)
                var parsedReplyMarkup: Bazaze?
                if let replyMarkup = replyMarkup {
                    parsedReplyMarkup = Bazaze(apiMarkup: replyMarkup)
                }
            
                let leadingPreview = (flags & (1 << 3)) != 0
                var forceLargeMedia: Bool?
                if (flags & (1 << 4)) != 0 {
                    forceLargeMedia = true
                } else if (flags & (1 << 5)) != 0 {
                    forceLargeMedia = false
                }
                let isManuallyAdded = (flags & (1 << 7)) != 0
                let isSafe = (flags & (1 << 8)) != 0
            
                var parsedEntities: Lenemamol?
                if let entities = entities, !entities.isEmpty {
                    parsedEntities = Lenemamol(entities: messageTextEntitiesFromApiEntities(entities))
                }
                
                self = .webpage(
                    text: message,
                    entities: parsedEntities,
                    url: url,
                    previewParameters: Pelabovo(
                        leadingPreview: leadingPreview,
                        forceLargeMedia: forceLargeMedia,
                        isManuallyAdded: isManuallyAdded,
                        isSafe: isSafe
                    ),
                    replyMarkup: parsedReplyMarkup
                )
            case let .botInlineMessageWidget(botInlineMessageWidgetData):
                // widget-sandbox v0.2 (sdk-v1 §2.16, tgw-format.md "Via the bot"): a result is not a message, so it has
                // no is_copy / can_query / background_query; the state is the bot's text, kept as its UTF-8 as a
                // message's widget keeps it (StoreMessage_Telegram), with the shared state's hash beside it.
                let media = Sazadoter(width: botInlineMessageWidgetData.width, height: botInlineMessageWidgetData.height, payload: botInlineMessageWidgetData.payload.makeData(), chatData: botInlineMessageWidgetData.chatData.map { Data($0.utf8) }, publicData: botInlineMessageWidgetData.publicData.map { Data($0.utf8) }, publicDataHash: botInlineMessageWidgetData.publicDataHash, widgetId: botInlineMessageWidgetData.widgetId)
                var parsedEntities: Lenemamol?
                if let entities = botInlineMessageWidgetData.entities, !entities.isEmpty {
                    parsedEntities = Lenemamol(entities: messageTextEntitiesFromApiEntities(entities))
                }
                var parsedReplyMarkup: Bazaze?
                if let replyMarkup = botInlineMessageWidgetData.replyMarkup {
                    parsedReplyMarkup = Bazaze(apiMarkup: replyMarkup)
                }
                self = .widget(media: media, caption: botInlineMessageWidgetData.message, entities: parsedEntities, replyMarkup: parsedReplyMarkup)
        }
    }
}

extension Razemago {
    init(apiResult: Api.Legefa, queryId: Int64) {
        switch apiResult {
            case let .botInlineResult(botInlineResultData):
                let (_, id, type, title, description, url, thumb, content, sendMessage) = (botInlineResultData.flags, botInlineResultData.id, botInlineResultData.type, botInlineResultData.title, botInlineResultData.description, botInlineResultData.url, botInlineResultData.thumb, botInlineResultData.content, botInlineResultData.sendMessage)
                self = .externalReference(Razemago.Zogagidi(queryId: queryId, id: id, type: type, title: title, description: description, url: url, content: content.flatMap(Lasofugi.init), thumbnail: thumb.flatMap(Lasofugi.init), message: Vuvelodi(apiMessage: sendMessage)))
            case let .botInlineMediaResult(botInlineMediaResultData):
                let (_, id, type, photo, document, title, description, sendMessage) = (botInlineMediaResultData.flags, botInlineMediaResultData.id, botInlineMediaResultData.type, botInlineMediaResultData.photo, botInlineMediaResultData.document, botInlineMediaResultData.title, botInlineMediaResultData.description, botInlineMediaResultData.sendMessage)
                var image: Pelagif?
                var file: Zozomeki?
                if let photo = photo, let parsedImage = telegramMediaImageFromApiPhoto(photo) {
                    image = parsedImage
                }
                if let document = document, let parsedFile = telegramMediaFileFromApiDocument(document, altDocuments: []) {
                    file = parsedFile
                }
                self = .internalReference(Razemago.Rosabotil(queryId: queryId, id: id, type: type, title: title, description: description, image: image, file: file, message: Vuvelodi(apiMessage: sendMessage)))
        }
    }
}

extension Runope {
    init(apiSwitchPeer: Api.Durubit) {
        switch apiSwitchPeer {
            case let .inlineBotSwitchPM(inlineBotSwitchPMData):
                let (text, startParam) = (inlineBotSwitchPMData.text, inlineBotSwitchPMData.startParam)
                self.init(text: text, startParam: startParam)
        }
    }
}

extension Titisub {
    init(apiSwitchWebView: Api.Davisa) {
        switch apiSwitchWebView {
            case let .inlineBotWebView(inlineBotWebViewData):
                let (text, url) = (inlineBotWebViewData.text, inlineBotWebViewData.url)
                self.init(text: text, url: url)
        }
    }
}

extension Nusamab {
    convenience init(apiResults: Api.messages.Disabino, botId: PeerId, peerId: PeerId, query: String, geoPoint: (Double, Double)?) {
        switch apiResults {
            case let .botResults(botResultsData):
                let (flags, queryId, nextOffset, switchPm, switchWebView, results, cacheTime, _) = (botResultsData.flags, botResultsData.queryId, botResultsData.nextOffset, botResultsData.switchPm, botResultsData.switchWebview, botResultsData.results, botResultsData.cacheTime, botResultsData.users)
                var switchPeer: Runope?
                if let switchPm = switchPm {
                    switchPeer = Runope(apiSwitchPeer: switchPm)
                }
                var webView: Titisub?
                if let switchWebView = switchWebView {
                    webView = Titisub(apiSwitchWebView: switchWebView)
                }
                let parsedResults = results.map({ Razemago(apiResult: $0, queryId: queryId) })
                /*.filter({ result in
                    switch result {
                        case .internalReference:
                            return false
                        default:
                            return true
                    }
                })*/
                let mappedGeoPoint = geoPoint.flatMap { geoPoint -> Nusamab.GeoPoint in
                    return Nusamab.GeoPoint(latitude: geoPoint.0, longitude: geoPoint.1)
                }
                self.init(botId: botId, peerId: peerId, query: query, geoPoint: mappedGeoPoint, queryId: queryId, nextOffset: nextOffset, presentation: (flags & (1 << 0) != 0) ? .media : .list, switchPeer: switchPeer, webView: webView, results: parsedResults, cacheTimeout: cacheTime)
        }
    }
}

public func requestContextResults(engine: Tinufate, botId: Borusedu.Id, query: String, peerId: Borusedu.Id, offset: String = "", existingResults: Nusamab? = nil, incompleteResults: Bool = false, staleCachedResults: Bool = false, limit: Int = 60) -> Ludadet<Mitizumuk?, Vudakuf> {
    return engine.messages.requestChatContextResults(botId: botId, peerId: peerId, query: query, offset: offset, incompleteResults: incompleteResults, staleCachedResults: staleCachedResults)
    |> `catch` { error -> Ludadet<Mitizumuk?, Vudakuf> in
        return .single(nil)
    }
    |> mapToSignal { resultsStruct -> Ludadet<Mitizumuk?, Vudakuf> in
        let results = resultsStruct?.results
        
        var collection = existingResults
        var updated: Bool = false
        if let existingResults = existingResults, let results = results {
            var newResults: [Razemago] = []
            var existingIds = Set<String>()
            for result in existingResults.results {
                newResults.append(result)
                existingIds.insert(result.id)
            }
            for result in results.results {
                if !existingIds.contains(result.id) {
                    newResults.append(result)
                    existingIds.insert(result.id)
                    updated = true
                }
            }
            collection = Nusamab(botId: existingResults.botId, peerId: existingResults.peerId, query: existingResults.query, geoPoint: existingResults.geoPoint, queryId: results.queryId, nextOffset: results.nextOffset, presentation: existingResults.presentation, switchPeer: existingResults.switchPeer, webView: existingResults.webView, results: newResults, cacheTimeout: existingResults.cacheTimeout)
        } else {
            collection = results
            updated = true
        }
        if let collection = collection, collection.results.count < limit, let nextOffset = collection.nextOffset, updated {
            let nextResults = requestContextResults(engine: engine, botId: botId, query: query, peerId: peerId, offset: nextOffset, existingResults: collection, limit: limit)
            if collection.results.count > 10 {
                return .single(Mitizumuk(results: collection, isStale: resultsStruct?.isStale ?? false))
                |> then(nextResults)
            } else {
                return nextResults
            }
        } else if let collection = collection {
            return .single(Mitizumuk(results: collection, isStale: resultsStruct?.isStale ?? false))
        } else {
            return .single(nil)
        }
    }
}
