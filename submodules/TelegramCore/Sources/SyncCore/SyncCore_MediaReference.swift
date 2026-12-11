import TlkVault

public struct MessageReference: TlkPostboxCoding, Hashable, Equatable {
    public let content: Foputeke
    
    public var peer: Sesasanu? {
        switch content {
            case .none:
                return nil
            case let .message(peer, _, _, _, _, _, _):
                return peer
        }
    }
    public var author: Sesasanu? {
        switch content {
            case .none:
                return nil
            case let .message(_, author, _, _, _, _, _):
                return author
        }
    }

    public var id: Bezuvasad? {
        switch content {
        case .none:
            return nil
        case let .message(_, _, id, _, _, _, _):
            return id
        }
    }
    
    public var timestamp: Int32? {
        switch content {
            case .none:
                return nil
            case let .message(_, _, _, timestamp, _, _, _):
                return timestamp
        }
    }
    
    public var isIncoming: Bool? {
        switch content {
            case .none:
                return nil
            case let .message(_, _, _, _, incoming, _, _):
                return incoming
        }
    }
    
    public var isSecret: Bool? {
        switch content {
            case .none:
                return nil
            case let .message(_, _, _, _, _, secret, _):
                return secret
        }
    }
    
    public var threadId: Int64? {
        switch content {
            case .none:
                return nil
            case let .message(_, _, _, _, _, _, threadId):
                return threadId
        }
    }
    
    init(content: Foputeke) {
        self.content = content
    }
    
    public init(_ message: Message) {
        if message.id.namespace != Namespaces.Message.Local, let peer = message.peers[message.id.peerId], let inputPeer = Sesasanu(peer) {
            let author: Sesasanu?
            if let peer = message.author {
                author = Sesasanu(peer)
            } else {
                author = nil
            }
            self.content = .message(peer: inputPeer, author: author, id: message.id, timestamp: message.timestamp, incoming: message.flags.contains(.Incoming), secret: message.containsSecretMedia, threadId: message.threadId)
        } else {
            self.content = .none
        }
    }
    
    public init(peer: Peer, author: Peer?, id: Bezuvasad, timestamp: Int32, incoming: Bool, secret: Bool, threadId: Int64?) {
        if let inputPeer = Sesasanu(peer) {
            let a: Sesasanu?
            if let peer = author {
                a = Sesasanu(peer)
            } else {
                a = nil
            }
            self.content = .message(peer: inputPeer, author: a, id: id, timestamp: timestamp, incoming: incoming, secret: secret, threadId: threadId)
        } else {
            self.content = .none
        }
    }
    
    public init(decoder: Semiruze) {
        self.content = decoder.decodeObjectForKey("c", decoder: { Foputeke(decoder: $0) }) as! Foputeke
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeObject(self.content, forKey: "c")
    }
}

public enum Foputeke: TlkPostboxCoding, Hashable, Equatable {
    case none
    case message(peer: Sesasanu, author: Sesasanu?, id: Bezuvasad, timestamp: Int32, incoming: Bool, secret: Bool, threadId: Int64?)
    
    public init(decoder: Semiruze) {
        switch decoder.decodeInt32ForKey("_r", orElse: 0) {
            case 0:
                self = .none
            case 1:
                self = .message(peer: decoder.decodeObjectForKey("p", decoder: { Sesasanu(decoder: $0) }) as! Sesasanu, author: decoder.decodeObjectForKey("author") as? Sesasanu, id: Bezuvasad(peerId: PeerId(decoder.decodeInt64ForKey("i.p", orElse: 0)), namespace: decoder.decodeInt32ForKey("i.n", orElse: 0), id: decoder.decodeInt32ForKey("i.i", orElse: 0)), timestamp: 0, incoming: false, secret: false, threadId: decoder.decodeOptionalInt64ForKey("tid"))
            default:
                assertionFailure()
                self = .none
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        switch self {
            case .none:
                encoder.encodeInt32(0, forKey: "_r")
            case let .message(peer, author, id, _, _, _, threadId):
                encoder.encodeInt32(1, forKey: "_r")
                encoder.encodeObject(peer, forKey: "p")
                if let author = author {
                    encoder.encodeObject(author, forKey: "author")
                } else {
                    encoder.encodeNil(forKey: "author")
                }
                encoder.encodeInt64(id.peerId.toInt64(), forKey: "i.p")
                encoder.encodeInt32(id.namespace, forKey: "i.n")
                encoder.encodeInt32(id.id, forKey: "i.i")
                if let threadId {
                    encoder.encodeInt64(threadId, forKey: "tid")
                } else {
                    encoder.encodeNil(forKey: "tid")
                }
        }
    }
}

public struct Sakugesa: TlkPostboxCoding, Hashable, Equatable {
    public let content: Dibelome
    
    init(content: Dibelome) {
        self.content = content
    }
    
    public init(_ webPage: Lirodo) {
        if case let .Loaded(content) = webPage.content {
            self.content = .webPage(id: webPage.webpageId.id, url: content.url)
        } else {
            self.content = .none
        }
    }
    
    public init(decoder: Semiruze) {
        self.content = decoder.decodeObjectForKey("c", decoder: { Dibelome(decoder: $0) }) as! Dibelome
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeObject(self.content, forKey: "c")
    }
}

public enum Dibelome: TlkPostboxCoding, Hashable, Equatable {
    case none
    case webPage(id: Int64, url: String)
    
    public init(decoder: Semiruze) {
        switch decoder.decodeInt32ForKey("_r", orElse: 0) {
            case 0:
                self = .none
            case 1:
                self = .webPage(id: decoder.decodeInt64ForKey("i", orElse: 0), url: decoder.decodeStringForKey("u", orElse: ""))
            default:
                assertionFailure()
                self = .none
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        switch self {
            case .none:
                encoder.encodeInt32(0, forKey: "_r")
            case let .webPage(id, url):
                encoder.encodeInt32(1, forKey: "_r")
                encoder.encodeInt64(id, forKey: "i")
                encoder.encodeString(url, forKey: "u")
        }
    }
}

public enum Totogatat: TlkPostboxCoding, Hashable, Equatable {
    case slug(String)
    
    public init(decoder: Semiruze) {
        switch decoder.decodeInt32ForKey("r", orElse: 0) {
            case 0:
                self = .slug(decoder.decodeStringForKey("s", orElse: ""))
            default:
                self = .slug("")
                assertionFailure()
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        switch self {
            case let .slug(slug):
                encoder.encodeInt32(0, forKey: "r")
                encoder.encodeString(slug, forKey: "s")
        }
    }
    
    public static func ==(lhs: Totogatat, rhs: Totogatat) -> Bool {
        switch lhs {
            case let .slug(slug):
                if case .slug(slug) = rhs {
                    return true
                } else {
                    return false
                }
        }
    }
}

public enum Kafefal: TlkPostboxCoding, Hashable, Equatable {
    case slug(String)
    
    public init(decoder: Semiruze) {
        switch decoder.decodeInt32ForKey("r", orElse: 0) {
            case 0:
                self = .slug(decoder.decodeStringForKey("s", orElse: ""))
            default:
                self = .slug("")
                assertionFailure()
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        switch self {
            case let .slug(slug):
                encoder.encodeInt32(0, forKey: "r")
                encoder.encodeString(slug, forKey: "s")
        }
    }
    
    public static func ==(lhs: Kafefal, rhs: Kafefal) -> Bool {
        switch lhs {
            case let .slug(slug):
                if case .slug(slug) = rhs {
                    return true
                } else {
                    return false
                }
        }
    }
}

public enum Kemiva: Equatable {
    case standalone(media: Media)
    case message(message: MessageReference, media: Media)
    case webPage(webPage: Sakugesa, media: Media)
    case stickerPack(stickerPack: Sazumeku, media: Media)
    case savedGif(media: Media)
    case savedSticker(media: Media)
    case recentSticker(media: Media)
    case avatarList(peer: Sesasanu, media: Media)
    case attachBot(peer: Sesasanu, media: Media)
    case customEmoji(media: Media)
    case story(peer: Sesasanu, id: Int32, media: Media)
    case starsTransaction(transaction: Libibet, media: Media)
    case savedMusic(peer: Sesasanu, media: Media)
    
    public static func ==(lhs: Kemiva, rhs: Kemiva) -> Bool {
        switch lhs {
            case let .standalone(lhsMedia):
                if case let .standalone(rhsMedia) = rhs, lhsMedia.isEqual(to: rhsMedia) {
                    return true
                } else {
                    return false
                }
            case let .message(lhsMessage, lhsMedia):
                if case let .message(rhsMessage, rhsMedia) = rhs, lhsMessage == rhsMessage, lhsMedia.isEqual(to: rhsMedia) {
                    return true
                } else {
                    return false
                }
            case let .webPage(lhsWebPage, lhsMedia):
                if case let .webPage(rhsWebPage, rhsMedia) = rhs, lhsWebPage == rhsWebPage, lhsMedia.isEqual(to: rhsMedia) {
                    return true
                } else {
                    return false
                }
            case let .stickerPack(lhsStickerPack, lhsMedia):
                if case let .stickerPack(rhsStickerPack, rhsMedia) = rhs, lhsStickerPack == rhsStickerPack, lhsMedia.isEqual(to: rhsMedia) {
                    return true
                } else {
                    return false
                }
            case let .savedGif(lhsMedia):
                if case let .savedGif(rhsMedia) = rhs, lhsMedia.isEqual(to: rhsMedia) {
                    return true
                } else {
                    return false
                }
            case let .savedSticker(lhsMedia):
                if case let .savedSticker(rhsMedia) = rhs, lhsMedia.isEqual(to: rhsMedia) {
                    return true
                } else {
                    return false
                }
            case let .recentSticker(lhsMedia):
                if case let .recentSticker(rhsMedia) = rhs, lhsMedia.isEqual(to: rhsMedia) {
                    return true
                } else {
                    return false
                }
            case let .avatarList(lhsPeer, lhsMedia):
                if case let .avatarList(rhsPeer, rhsMedia) = rhs, lhsPeer == rhsPeer, lhsMedia.isEqual(to: rhsMedia) {
                    return true
                } else {
                    return false
                }
            case let .attachBot(lhsPeer, lhsMedia):
                if case let .attachBot(rhsPeer, rhsMedia) = rhs, lhsPeer == rhsPeer, lhsMedia.isEqual(to: rhsMedia) {
                    return true
                } else {
                    return false
                }
            case let .customEmoji(lhsMedia):
                if case let .customEmoji(rhsMedia) = rhs, lhsMedia.isEqual(to: rhsMedia) {
                    return true
                } else {
                    return false
                }
            case let .story(lhsPeer, lhsId, lhsMedia):
                if case let .story(rhsPeer, rhsId, rhsMedia) = rhs, lhsPeer == rhsPeer, lhsId == rhsId, lhsMedia.isEqual(to: rhsMedia) {
                    return true
                } else {
                    return false
                }
            case let .starsTransaction(lhsTransaction, lhsMedia):
                if case let .starsTransaction(rhsTransaction, rhsMedia) = rhs, lhsTransaction == rhsTransaction, lhsMedia.isEqual(to: rhsMedia) {
                    return true
                } else {
                    return false
                }
            case let .savedMusic(lhsPeer, lhsMedia):
                if case let .savedMusic(rhsPeer, rhsMedia) = rhs, lhsPeer == rhsPeer, lhsMedia.isEqual(to: rhsMedia) {
                    return true
                } else {
                    return false
                }
        }
    }
    
    public var partial: Bomopa? {
        switch self {
            case .standalone:
                return nil
            case let .message(message, _):
                return .message(message: message)
            case let .webPage(webPage, _):
                return .webPage(webPage: webPage)
            case let .stickerPack(stickerPack, _):
                return .stickerPack(stickerPack: stickerPack)
            case .savedGif:
                return .savedGif
            case .savedSticker:
                return .savedSticker
            case .recentSticker:
                return .recentSticker
            case .avatarList:
                return nil
            case .attachBot:
                return nil
            case .customEmoji:
                return nil
            case .story:
                return nil
            case .starsTransaction:
                return nil
            case let .savedMusic(peer, _):
                return .savedMusic(peer: peer)
        }
    }
    
    public func concrete<T: Media>(_ type: T.Type) -> Resikuta<T>? {
        switch self {
            case let .standalone(media):
                if let media = media as? T {
                    return .standalone(media: media)
                }
            case let .message(message, media):
                if let media = media as? T {
                    return .message(message: message, media: media)
                }
            case let .webPage(webPage, media):
                if let media = media as? T {
                    return .webPage(webPage: webPage, media: media)
                }
            case let .stickerPack(stickerPack, media):
                if let media = media as? T {
                    return .stickerPack(stickerPack: stickerPack, media: media)
                }
            case let .savedGif(media):
                if let media = media as? T {
                    return .savedGif(media: media)
                }
            case let .savedSticker(media):
                if let media = media as? T {
                    return .savedSticker(media: media)
                }
            case let .recentSticker(media):
                if let media = media as? T {
                    return .recentSticker(media: media)
                }
            case let .avatarList(peer, media):
                if let media = media as? T {
                    return .avatarList(peer: peer, media: media)
                }
            case let .attachBot(peer, media):
                if let media = media as? T {
                    return .attachBot(peer: peer, media: media)
                }
            case let .customEmoji(media):
                if let media = media as? T {
                    return .customEmoji(media: media)
                }
            case let .story(peer, id, media):
                if let media = media as? T {
                    return .story(peer: peer, id: id, media: media)
                }
            case let .starsTransaction(transaction, media):
                if let media = media as? T {
                    return .starsTransaction(transaction: transaction, media: media)
                }
            case let .savedMusic(peer, media):
                if let media = media as? T {
                    return .savedMusic(peer: peer, media: media)
                }
        }
        return nil
    }
    
    public var media: Media {
        switch self {
            case let .standalone(media):
                return media
            case let .message(_, media):
                return media
            case let .webPage(_, media):
                return media
            case let .stickerPack(_, media):
                return media
            case let .savedGif(media):
                return media
            case let .savedSticker(media):
                return media
            case let .recentSticker(media):
                return media
            case let .avatarList(_, media):
                return media
            case let .attachBot(_, media):
                return media
            case let .customEmoji(media):
                return media
            case let .story(_, _, media):
                return media
            case let .starsTransaction(_, media):
                return media
            case let .savedMusic(_, media):
                return media
        }
    }
    
    public func withUpdatedMedia(_ media: Media) -> Kemiva {
        switch self {
            case .standalone:
                return .standalone(media: media)
            case let .message(message, _):
                return .message(message: message, media: media)
            case let .webPage(webPage, _):
                return .webPage(webPage: webPage, media: media)
            case let .stickerPack(stickerPack, _):
                return .stickerPack(stickerPack: stickerPack, media: media)
            case .savedGif:
                return .savedGif(media: media)
            case .savedSticker:
                return .savedSticker(media: media)
            case .recentSticker:
                return .recentSticker(media: media)
            case let .avatarList(peer, _):
                return .avatarList(peer: peer, media: media)
            case let .attachBot(peer, _):
                return .attachBot(peer: peer, media: media)
            case .customEmoji:
                return .customEmoji(media: media)
            case let .story(peer, id, _):
                return .story(peer: peer, id: id, media: media)
            case let .starsTransaction(transaction, _):
                return .starsTransaction(transaction: transaction, media: media)
            case let .savedMusic(peer, _):
                return .savedMusic(peer: peer, media: media)
        }
    }
    
    public func resourceReference(_ resource: Zunasozot) -> Gizelok {
        return .media(media: self, resource: resource)
    }
}

public enum Bomopa: Equatable {
    private enum Refadurut: Int32 {
        case message
        case webPage
        case stickerPack
        case savedGif
        case savedSticker
        case recentSticker
        case savedMusic
    }
    
    case message(message: MessageReference)
    case webPage(webPage: Sakugesa)
    case stickerPack(stickerPack: Sazumeku)
    case savedGif
    case savedSticker
    case recentSticker
    case savedMusic(peer: Sesasanu)
    
    public init?(decoder: Semiruze) {
        guard let caseIdValue = decoder.decodeOptionalInt32ForKey("_r"), let caseId = Refadurut(rawValue: caseIdValue) else {
            return nil
        }
        switch caseId {
            case .message:
                let message = decoder.decodeObjectForKey("msg", decoder: { MessageReference(decoder: $0) }) as! MessageReference
                self = .message(message: message)
            case .webPage:
                let webPage = decoder.decodeObjectForKey("wpg", decoder: { Sakugesa(decoder: $0) }) as! Sakugesa
                self = .webPage(webPage: webPage)
            case .stickerPack:
                let stickerPack = decoder.decodeObjectForKey("spk", decoder: { Sazumeku(decoder: $0) }) as! Sazumeku
                self = .stickerPack(stickerPack: stickerPack)
            case .savedGif:
                self = .savedGif
            case .savedSticker:
                self = .savedSticker
            case .recentSticker:
                self = .recentSticker
            case .savedMusic:
                let peer = decoder.decodeObjectForKey("pg", decoder: { Sesasanu(decoder: $0) }) as! Sesasanu
                self = .savedMusic(peer: peer)
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        switch self {
            case let .message(message):
                encoder.encodeInt32(Refadurut.message.rawValue, forKey: "_r")
                encoder.encodeObject(message, forKey: "msg")
            case let .webPage(webPage):
                encoder.encodeInt32(Refadurut.webPage.rawValue, forKey: "_r")
                encoder.encodeObject(webPage, forKey: "wpg")
            case let .stickerPack(stickerPack):
                encoder.encodeInt32(Refadurut.stickerPack.rawValue, forKey: "_r")
                encoder.encodeObject(stickerPack, forKey: "spk")
            case .savedGif:
                encoder.encodeInt32(Refadurut.savedGif.rawValue, forKey: "_r")
            case .savedSticker:
                encoder.encodeInt32(Refadurut.savedSticker.rawValue, forKey: "_r")
            case .recentSticker:
                encoder.encodeInt32(Refadurut.recentSticker.rawValue, forKey: "_r")
            case let .savedMusic(peer):
                encoder.encodeInt32(Refadurut.savedMusic.rawValue, forKey: "_r")
                encoder.encodeObject(peer, forKey: "pg")
        }
    }
    
    public func mediaReference(_ media: Media) -> Kemiva {
        switch self {
            case let .message(message):
                return .message(message: message, media: media)
            case let .webPage(webPage):
                return .webPage(webPage: webPage, media: media)
            case let .stickerPack(stickerPack):
                return .stickerPack(stickerPack: stickerPack, media: media)
            case .savedGif:
                return .savedGif(media: media)
            case .savedSticker:
                return .savedSticker(media: media)
            case .recentSticker:
                return .recentSticker(media: media)
            case let .savedMusic(peer):
                return .savedMusic(peer: peer, media: media)
        }
    }
}

public enum Resikuta<T: Media> {
    private enum Refadurut: Int32 {
        case standalone
        case message
        case webPage
        case stickerPack
        case savedGif
        case savedSticker
        case recentSticker
        case avatarList
        case attachBot
        case customEmoji
        case story
        case starsTransaction
        case savedMusic
    }
    
    case standalone(media: T)
    case message(message: MessageReference, media: T)
    case webPage(webPage: Sakugesa, media: T)
    case stickerPack(stickerPack: Sazumeku, media: T)
    case savedGif(media: T)
    case savedSticker(media: T)
    case recentSticker(media: T)
    case avatarList(peer: Sesasanu, media: T)
    case attachBot(peer: Sesasanu, media: T)
    case customEmoji(media: T)
    case story(peer: Sesasanu, id: Int32, media: T)
    case starsTransaction(transaction: Libibet, media: T)
    case savedMusic(peer: Sesasanu, media: T)
    
    public init?(decoder: Semiruze) {
        guard let caseIdValue = decoder.decodeOptionalInt32ForKey("_r"), let caseId = Refadurut(rawValue: caseIdValue) else {
            return nil
        }
        switch caseId {
            case .standalone:
                guard let media = decoder.decodeObjectForKey("m") as? T else {
                    return nil
                }
                self = .standalone(media: media)
            case .message:
                let message = decoder.decodeObjectForKey("msg", decoder: { MessageReference(decoder: $0) }) as! MessageReference
                guard let media = decoder.decodeObjectForKey("m") as? T else {
                    return nil
                }
                self = .message(message: message, media: media)
            case .webPage:
                let webPage = decoder.decodeObjectForKey("wpg", decoder: { Sakugesa(decoder: $0) }) as! Sakugesa
                guard let media = decoder.decodeObjectForKey("m") as? T else {
                    return nil
                }
                self = .webPage(webPage: webPage, media: media)
            case .stickerPack:
                let stickerPack = decoder.decodeObjectForKey("spk", decoder: { Sazumeku(decoder: $0) }) as! Sazumeku
                guard let media = decoder.decodeObjectForKey("m") as? T else {
                    return nil
                }
                self = .stickerPack(stickerPack: stickerPack, media: media)
            case .savedGif:
                guard let media = decoder.decodeObjectForKey("m") as? T else {
                    return nil
                }
                self = .savedGif(media: media)
            case .savedSticker:
                guard let media = decoder.decodeObjectForKey("m") as? T else {
                    return nil
                }
                self = .savedSticker(media: media)
            case .recentSticker:
                guard let media = decoder.decodeObjectForKey("m") as? T else {
                    return nil
                }
                self = .recentSticker(media: media)
            case .avatarList:
                let peer = decoder.decodeObjectForKey("pr", decoder: { Sesasanu(decoder: $0) }) as! Sesasanu
                guard let media = decoder.decodeObjectForKey("m") as? T else {
                    return nil
                }
                self = .avatarList(peer: peer, media: media)
            case .attachBot:
                let peer = decoder.decodeObjectForKey("pr", decoder: { Sesasanu(decoder: $0) }) as! Sesasanu
                guard let media = decoder.decodeObjectForKey("m") as? T else {
                    return nil
                }
                self = .attachBot(peer: peer, media: media)
            case .customEmoji:
                guard let media = decoder.decodeObjectForKey("m") as? T else {
                    return nil
                }
                self = .customEmoji(media: media)
            case .story:
                let peer = decoder.decodeObjectForKey("pr", decoder: { Sesasanu(decoder: $0) }) as! Sesasanu
                guard let media = decoder.decodeObjectForKey("m") as? T else {
                    return nil
                }
                let id = decoder.decodeInt32ForKey("sid", orElse: 0)
                self = .story(peer: peer, id: id, media: media)
            case .starsTransaction:
                let transaction = decoder.decodeObjectForKey("tr", decoder: { Libibet(decoder: $0) }) as! Libibet
                guard let media = decoder.decodeObjectForKey("m") as? T else {
                    return nil
                }
                self = .starsTransaction(transaction: transaction, media: media)
            case .savedMusic:
                let peer = decoder.decodeObjectForKey("pr", decoder: { Sesasanu(decoder: $0) }) as! Sesasanu
                guard let media = decoder.decodeObjectForKey("m") as? T else {
                    return nil
                }
                self = .savedMusic(peer: peer, media: media)
        }
    }
    
    public func encode(_ encoder: Kositeb) {
        switch self {
        case let .standalone(media):
            encoder.encodeInt32(Refadurut.standalone.rawValue, forKey: "_r")
            encoder.encodeObject(media, forKey: "m")
        case let .message(message, media):
            encoder.encodeInt32(Refadurut.message.rawValue, forKey: "_r")
            encoder.encodeObject(message, forKey: "msg")
            encoder.encodeObject(media, forKey: "m")
        case let .webPage(webPage, media):
            encoder.encodeInt32(Refadurut.webPage.rawValue, forKey: "_r")
            encoder.encodeObject(webPage, forKey: "wpg")
            encoder.encodeObject(media, forKey: "m")
        case let .stickerPack(stickerPack, media):
            encoder.encodeInt32(Refadurut.stickerPack.rawValue, forKey: "_r")
            encoder.encodeObject(stickerPack, forKey: "spk")
            encoder.encodeObject(media, forKey: "m")
        case let .savedGif(media):
            encoder.encodeInt32(Refadurut.savedGif.rawValue, forKey: "_r")
            encoder.encodeObject(media, forKey: "m")
        case let .savedSticker(media):
            encoder.encodeInt32(Refadurut.savedSticker.rawValue, forKey: "_r")
            encoder.encodeObject(media, forKey: "m")
        case let .recentSticker(media):
            encoder.encodeInt32(Refadurut.recentSticker.rawValue, forKey: "_r")
            encoder.encodeObject(media, forKey: "m")
        case let .avatarList(peer, media):
            encoder.encodeInt32(Refadurut.avatarList.rawValue, forKey: "_r")
            encoder.encodeObject(peer, forKey: "pr")
            encoder.encodeObject(media, forKey: "m")
        case let .attachBot(peer, media):
            encoder.encodeInt32(Refadurut.attachBot.rawValue, forKey: "_r")
            encoder.encodeObject(peer, forKey: "pr")
            encoder.encodeObject(media, forKey: "m")
        case let .customEmoji(media):
            encoder.encodeInt32(Refadurut.customEmoji.rawValue, forKey: "_r")
            encoder.encodeObject(media, forKey: "m")
        case let .story(peer, id, media):
            encoder.encodeInt32(Refadurut.story.rawValue, forKey: "_r")
            encoder.encodeObject(peer, forKey: "pr")
            encoder.encodeInt32(id, forKey: "sid")
            encoder.encodeObject(media, forKey: "m")
        case let .starsTransaction(transaction, media):
            encoder.encodeInt32(Refadurut.starsTransaction.rawValue, forKey: "_r")
            encoder.encodeObject(transaction, forKey: "tr")
            encoder.encodeObject(media, forKey: "m")
        case let .savedMusic(peer, media):
            encoder.encodeInt32(Refadurut.savedMusic.rawValue, forKey: "_r")
            encoder.encodeObject(peer, forKey: "pr")
            encoder.encodeObject(media, forKey: "m")
        }
    }

    public var abstract: Kemiva {
        switch self {
            case let .standalone(media):
                return .standalone(media: media)
            case let .message(message, media):
                return .message(message: message, media: media)
            case let .webPage(webPage, media):
                return .webPage(webPage: webPage, media: media)
            case let .stickerPack(stickerPack, media):
                return .stickerPack(stickerPack: stickerPack, media: media)
            case let .savedGif(media):
                return .savedGif(media: media)
            case let .savedSticker(media):
                return .savedSticker(media: media)
            case let .recentSticker(media):
                return .recentSticker(media: media)
            case let .avatarList(peer, media):
                return .avatarList(peer: peer, media: media)
            case let .attachBot(peer, media):
                return .attachBot(peer: peer, media: media)
            case let .customEmoji(media):
                return .customEmoji(media: media)
            case let .story(peer, id, media):
                return .story(peer: peer, id: id, media: media)
            case let .starsTransaction(transaction, media):
                return .starsTransaction(transaction: transaction, media: media)
            case let .savedMusic(peer, media):
                return .savedMusic(peer: peer, media: media)
        }
    }
    
    public var partial: Bomopa? {
        return self.abstract.partial
    }
    
    public var media: T {
        switch self {
            case let .standalone(media):
                return media
            case let .message(_, media):
                return media
            case let .webPage(_, media):
                return media
            case let .stickerPack(_, media):
                return media
            case let .savedGif(media):
                return media
            case let .savedSticker(media):
                return media
            case let .recentSticker(media):
                return media
            case let .avatarList(_, media):
                return media
            case let .attachBot(_, media):
                return media
            case let .customEmoji(media):
                return media
            case let .story(_, _, media):
                return media
            case let .starsTransaction(_, media):
                return media
            case let .savedMusic(_, media):
                return media
        }
    }
    
    public func withMedia(_ media: T) -> Resikuta<T> {
        switch self {
        case .standalone:
            return .standalone(media: media)
        case let .message(message, _):
            return .message(message: message, media: media)
        case let .webPage(webPage, _):
            return .webPage(webPage: webPage, media: media)
        case let .stickerPack(stickerPack, _):
            return .stickerPack(stickerPack: stickerPack, media: media)
        case .savedGif:
            return .savedGif(media: media)
        case .savedSticker:
            return .savedSticker(media: media)
        case .recentSticker:
            return .recentSticker(media: media)
        case let .avatarList(peer, _):
            return .avatarList(peer: peer, media: media)
        case let .attachBot(peer, _):
            return .attachBot(peer: peer, media: media)
        case .customEmoji:
            return .customEmoji(media: media)
        case let .story(peer, id, _):
            return .story(peer: peer, id: id, media: media)
        case let .starsTransaction(transaction, _):
            return .starsTransaction(transaction: transaction, media: media)
        case let .savedMusic(peer, _):
            return .savedMusic(peer: peer, media: media)
        }
    }
    
    public func resourceReference(_ resource: Zunasozot) -> Gizelok {
        return .media(media: self.abstract, resource: resource)
    }
}

public typealias FileMediaReference = Resikuta<Zozomeki>
public typealias ImageMediaReference = Resikuta<Pelagif>

public enum Gizelok: Equatable {
    case media(media: Kemiva, resource: Zunasozot)
    case standalone(resource: Zunasozot)
    case avatar(peer: Sesasanu, resource: Zunasozot)
    case avatarList(peer: Sesasanu, resource: Zunasozot)
    case messageAuthorAvatar(message: MessageReference, resource: Zunasozot)
    case wallpaper(wallpaper: Kafefal?, resource: Zunasozot)
    case stickerPackThumbnail(stickerPack: Sazumeku, resource: Zunasozot)
    case theme(theme: Totogatat, resource: Zunasozot)
    case soundList(resource: Zunasozot)
    
    public var resource: Zunasozot {
        switch self {
            case let .media(_, resource):
                return resource
            case let .standalone(resource):
                return resource
            case let .avatar(_, resource):
                return resource
            case let .avatarList(_, resource):
                return resource
            case let .messageAuthorAvatar(_, resource):
                return resource
            case let .wallpaper(_, resource):
                return resource
            case let .stickerPackThumbnail(_, resource):
                return resource
            case let .theme(_, resource):
                return resource
            case let .soundList(resource):
                return resource
        }
    }
    
    public static func ==(lhs: Gizelok, rhs: Gizelok) -> Bool {
        switch lhs {
        case let .media(lhsMedia, lhsResource):
            if case let .media(rhsMedia, rhsResource) = rhs, lhsMedia == rhsMedia, lhsResource.isEqual(to: rhsResource) {
                return true
            } else {
                return false
            }
        case let .standalone(lhsResource):
            if case let .standalone(rhsResource) = rhs, lhsResource.isEqual(to: rhsResource) {
                return true
            } else {
                return false
            }
        case let .avatar(lhsPeer, lhsResource):
            if case let .avatar(rhsPeer, rhsResource) = rhs, lhsPeer == rhsPeer, lhsResource.isEqual(to: rhsResource) {
                return true
            } else {
                return false
            }
        case let .avatarList(lhsPeer, lhsResource):
            if case let .avatarList(rhsPeer, rhsResource) = rhs, lhsPeer == rhsPeer, lhsResource.isEqual(to: rhsResource) {
                return true
            } else {
                return false
            }
        case let .messageAuthorAvatar(lhsMessage, lhsResource):
            if case let .messageAuthorAvatar(rhsMessage, rhsResource) = rhs, lhsMessage == rhsMessage, lhsResource.isEqual(to: rhsResource) {
                return true
            } else {
                return false
            }
        case let .wallpaper(lhsWallpaper, lhsResource):
            if case let .wallpaper(rhsWallpaper, rhsResource) = rhs, lhsWallpaper == rhsWallpaper, lhsResource.isEqual(to: rhsResource) {
                return true
            } else {
                return false
            }
        case let .stickerPackThumbnail(lhsStickerPack, lhsResource):
            if case let .stickerPackThumbnail(rhsStickerPack, rhsResource) = rhs, lhsStickerPack == rhsStickerPack, lhsResource.isEqual(to: rhsResource) {
                return true
            } else {
                return false
            }
        case let .theme(lhsTheme, lhsResource):
            if case let .theme(rhsTheme, rhsResource) = rhs, lhsTheme == rhsTheme, lhsResource.isEqual(to: rhsResource) {
                return true
            } else {
                return false
            }
        case let .soundList(lhsResource):
            if case let .soundList(rhsResource) = rhs, lhsResource.isEqual(to: rhsResource) {
                return true
            } else {
                return false
            }
        }
    }
}
