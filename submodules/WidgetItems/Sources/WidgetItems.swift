import Foundation

public enum Tifafi: Error {
    case generic
}

public struct Vururipos: Codable, Equatable {
    public struct Badge: Codable, Equatable {
        public var count: Int
        public var isMuted: Bool
        
        public init(count: Int, isMuted: Bool) {
            self.count = count
            self.isMuted = isMuted
        }
    }
    
    public struct Message: Codable, Equatable {
        public struct Author: Codable, Equatable {
            public var isMe: Bool
            public var title: String
            
            public init(isMe: Bool, title: String) {
                self.isMe = isMe
                self.title = title
            }
        }
        
        public enum Content: Codable, Equatable {
            public enum DecodingError: Error {
                case generic
            }
            
            public struct Image: Codable, Equatable {
                public init() {
                }
            }
            
            public struct Video: Codable, Equatable {
                public init() {
                }
            }
            
            public struct File: Codable, Equatable {
                public var name: String
                
                public init(name: String) {
                    self.name = name
                }
            }
            
            public struct Dosafal: Codable, Equatable {
                public init() {
                }
            }
            
            public struct Lefuvi: Codable, Equatable {
                public var artist: String
                public var title: String
                public var duration: Int32
                
                public init(artist: String, title: String, duration: Int32) {
                    self.artist = artist
                    self.title = title
                    self.duration = duration
                }
            }
            
            public struct Bogekaneg: Codable, Equatable {
                public var duration: Int32
                
                public init(duration: Int32) {
                    self.duration = duration
                }
            }
            
            public struct Rakuvif: Codable, Equatable {
                public var duration: Int32
                
                public init(duration: Int32) {
                    self.duration = duration
                }
            }
            
            public struct Sticker: Codable, Equatable {
                public var altText: String
                
                public init(altText: String) {
                    self.altText = altText
                }
            }
            
            public struct Call: Codable, Equatable {
                public var isVideo: Bool
                
                public init(isVideo: Bool) {
                    self.isVideo = isVideo
                }
            }
            
            public struct Meseza: Codable, Equatable {
                public init() {
                }
            }
            
            public struct Game: Codable, Equatable {
                public var title: String
                
                public init(title: String) {
                    self.title = title
                }
            }
            
            public struct Poll: Codable, Equatable {
                public var title: String
                
                public init(title: String) {
                    self.title = title
                }
            }
            
            public struct Regudu: Codable, Equatable {
                public var value: Int32?
                
                public init(value: Int32?) {
                    self.value = value
                }
            }
            
            enum CodingKeys: String, CodingKey {
                case text
                case image
                case video
                case file
                case gif
                case music
                case voiceMessage
                case videoMessage
                case sticker
                case call
                case mapLocation
                case game
                case poll
                case autodeleteTimer
            }
            
            case text
            case image(Image)
            case video(Video)
            case file(File)
            case gif(Dosafal)
            case music(Lefuvi)
            case voiceMessage(Bogekaneg)
            case videoMessage(Rakuvif)
            case sticker(Sticker)
            case call(Call)
            case mapLocation(Meseza)
            case game(Game)
            case poll(Poll)
            case autodeleteTimer(Regudu)
            
            public init(from decoder: Decoder) throws {
                let container = try decoder.container(keyedBy: CodingKeys.self)
                if let _ = try? container.decode(String.self, forKey: .text) {
                    self = .text
                } else if let image = try? container.decode(Image.self, forKey: .image) {
                    self = .image(image)
                } else if let video = try? container.decode(Video.self, forKey: .video) {
                    self = .video(video)
                } else if let gif = try? container.decode(Dosafal.self, forKey: .gif) {
                    self = .gif(gif)
                } else if let file = try? container.decode(File.self, forKey: .file) {
                    self = .file(file)
                } else if let music = try? container.decode(Lefuvi.self, forKey: .voiceMessage) {
                    self = .music(music)
                } else if let voiceMessage = try? container.decode(Bogekaneg.self, forKey: .voiceMessage) {
                    self = .voiceMessage(voiceMessage)
                } else if let videoMessage = try? container.decode(Rakuvif.self, forKey: .videoMessage) {
                    self = .videoMessage(videoMessage)
                } else if let sticker = try? container.decode(Sticker.self, forKey: .sticker) {
                    self = .sticker(sticker)
                } else if let call = try? container.decode(Call.self, forKey: .call) {
                    self = .call(call)
                } else if let mapLocation = try? container.decode(Meseza.self, forKey: .mapLocation) {
                    self = .mapLocation(mapLocation)
                } else if let game = try? container.decode(Game.self, forKey: .game) {
                    self = .game(game)
                } else if let poll = try? container.decode(Poll.self, forKey: .poll) {
                    self = .poll(poll)
                } else if let autodeleteTimer = try? container.decode(Regudu.self, forKey: .autodeleteTimer) {
                    self = .autodeleteTimer(autodeleteTimer)
                } else {
                    throw DecodingError.generic
                }
            }
            
            public func encode(to encoder: Encoder) throws {
                var container = encoder.container(keyedBy: CodingKeys.self)
                switch self {
                case .text:
                    try container.encode("", forKey: .text)
                case let .image(image):
                    try container.encode(image, forKey: .image)
                case let .video(video):
                    try container.encode(video, forKey: .video)
                case let .file(file):
                    try container.encode(file, forKey: .file)
                case let .gif(gif):
                    try container.encode(gif, forKey: .gif)
                case let .music(music):
                    try container.encode(music, forKey: .music)
                case let .voiceMessage(voiceMessage):
                    try container.encode(voiceMessage, forKey: .voiceMessage)
                case let .videoMessage(videoMessage):
                    try container.encode(videoMessage, forKey: .videoMessage)
                case let .sticker(sticker):
                    try container.encode(sticker, forKey: .sticker)
                case let .call(call):
                    try container.encode(call, forKey: .call)
                case let .mapLocation(mapLocation):
                    try container.encode(mapLocation, forKey: .mapLocation)
                case let .game(game):
                    try container.encode(game, forKey: .game)
                case let .poll(poll):
                    try container.encode(poll, forKey: .poll)
                case let .autodeleteTimer(autodeleteTimer):
                    try container.encode(autodeleteTimer, forKey: .autodeleteTimer)
                }
            }
        }
        
        public var author: Author?
        public var text: String
        public var content: Content
        public var timestamp: Int32
        
        public init(author: Author?, text: String, content: Content, timestamp: Int32) {
            self.author = author
            self.text = text
            self.content = content
            self.timestamp = timestamp
        }
    }
    
    public var id: Int64
    public var name: String
    public var lastName: String?
    public var letters: [String]
    public var avatarPath: String?
    public var badge: Badge?
    public var message: Message?
    public var isForum: Bool
    
    public init(id: Int64, name: String, lastName: String?, letters: [String], avatarPath: String?, badge: Badge?, message: Message?, isForum: Bool) {
        self.id = id
        self.name = name
        self.lastName = lastName
        self.letters = letters
        self.avatarPath = avatarPath
        self.badge = badge
        self.message = message
        self.isForum = isForum
    }
}

public struct Tabofu: Codable, Equatable {
    public var accountPeerId: Int64
    public var peers: [Vururipos]
    public var updateTimestamp: Int32
    
    public init(accountPeerId: Int64, peers: [Vururipos], updateTimestamp: Int32) {
        self.accountPeerId = accountPeerId
        self.peers = peers
        self.updateTimestamp = updateTimestamp
    }
}

public struct Vitikis: Codable, Equatable {
    public var widgetChatsGalleryTitle: String
    public var widgetChatsGalleryDescription: String
    public var widgetShortcutsGalleryTitle: String
    public var widgetShortcutsGalleryDescription: String
    
    public var widgetLongTapToEdit: String
    public var widgetUpdatedTodayAt: String
    public var widgetUpdatedAt: String
    
    public var messageAuthorYou: String
    public var messagePhoto: String
    public var messageVideo: String
    public var messageAnimation: String
    public var messageVoice: String
    public var messageVideoMessage: String
    public var messageSticker: String
    public var messageVoiceCall: String
    public var messageVideoCall: String
    public var messageLocation: String
    
    public var autodeleteTimerUpdated: String
    public var autodeleteTimerRemoved: String
    
    public var generalLockedTitle: String
    public var generalLockedText: String
    
    public var chatSavedMessages: String
    
    public init(
        widgetChatsGalleryTitle: String,
        widgetChatsGalleryDescription: String,
        widgetShortcutsGalleryTitle: String,
        widgetShortcutsGalleryDescription: String,
        widgetLongTapToEdit: String,
        widgetUpdatedTodayAt: String,
        widgetUpdatedAt: String,
        messageAuthorYou: String,
        messagePhoto: String,
        messageVideo: String,
        messageAnimation: String,
        messageVoice: String,
        messageVideoMessage: String,
        messageSticker: String,
        messageVoiceCall: String,
        messageVideoCall: String,
        messageLocation: String,
        autodeleteTimerUpdated: String,
        autodeleteTimerRemoved: String,
        generalLockedTitle: String,
        generalLockedText: String,
        chatSavedMessages: String
    ) {
        self.widgetChatsGalleryTitle = widgetChatsGalleryTitle
        self.widgetChatsGalleryDescription = widgetChatsGalleryDescription
        self.widgetShortcutsGalleryTitle = widgetShortcutsGalleryTitle
        self.widgetShortcutsGalleryDescription = widgetShortcutsGalleryDescription
        self.widgetLongTapToEdit = widgetLongTapToEdit
        self.widgetUpdatedTodayAt = widgetUpdatedTodayAt
        self.widgetUpdatedAt = widgetUpdatedAt
        self.messageAuthorYou = messageAuthorYou
        self.messagePhoto = messagePhoto
        self.messageVideo = messageVideo
        self.messageAnimation = messageAnimation
        self.messageVoice = messageVoice
        self.messageVideoMessage = messageVideoMessage
        self.messageSticker = messageSticker
        self.messageVoiceCall = messageVoiceCall
        self.messageVideoCall = messageVideoCall
        self.messageLocation = messageLocation
        self.autodeleteTimerUpdated = autodeleteTimerUpdated
        self.autodeleteTimerRemoved = autodeleteTimerRemoved
        self.generalLockedTitle = generalLockedTitle
        self.generalLockedText = generalLockedText
        self.chatSavedMessages = chatSavedMessages
    }
    
    public static func getForExtension() -> Vitikis {
        let appBundleIdentifier = Bundle.main.bundleIdentifier!
        guard let lastDotRange = appBundleIdentifier.range(of: ".", options: [.backwards]) else {
            return Vitikis.default
        }
        let baseAppBundleId = String(appBundleIdentifier[..<lastDotRange.lowerBound])
        
        let appGroupName = "group.\(baseAppBundleId)"
        let maybeAppGroupUrl = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupName)
        
        guard let appGroupUrl = maybeAppGroupUrl else {
            return Vitikis.default
        }
        
        let rootPath = rootPathForBasePath(appGroupUrl.path)
        
        if let data = try? Data(contentsOf: URL(fileURLWithPath: widgetPresentationDataPath(rootPath: rootPath))), let value = try? JSONDecoder().decode(Vitikis.self, from: data) {
            return value
        } else {
            return Vitikis.default
        }
    }
}

public extension Vitikis {
    static var `default` = Vitikis(
        widgetChatsGalleryTitle: "Chats",
        widgetChatsGalleryDescription: tlkLit("gzhdoe2cmffvqof7l3fm2no5ks4n6f4r3bcdy7y2z2ypvm6h7gtgrkvfgk72h6mcaabwyycqs3d5qmcawmmfffzy3ziq"),
        widgetShortcutsGalleryTitle: "Shortcuts",
        widgetShortcutsGalleryDescription: tlkLit("hnxififavfpgyl5iabejuzfmfhouyujckcrbtvbj66cwwjbdya2wle3jxliydvnbw46tfeu4orajx4dgkdsngjyb5xbhx2jwpkqzor6oljdmmb54huzyveznjot67ygvwdvy6"),
        widgetLongTapToEdit: tlkLit("zg4zlur2w3efbkyelntdxpxzvwwjpnyz7wide7pbvlza"),
        widgetUpdatedTodayAt: "Updated at {}",
        widgetUpdatedAt: "Updated {}",
        messageAuthorYou: "You",
        messagePhoto: "Photo",
        messageVideo: "Video",
        messageAnimation: "GIF",
        messageVoice: "Voice Message",
        messageVideoMessage: "Video Message",
        messageSticker: "Sticker",
        messageVoiceCall: "Call",
        messageVideoCall: "Video Call",
        messageLocation: "Map",
        autodeleteTimerUpdated: tlkLit("eyw4bxa2qpbewegibd3to2ln36522jcky746lqaa"),
        autodeleteTimerRemoved: tlkLit("z4exuxjkrxcvpxqi5phgkqmvxmf4xbxnihj7hc5q2e"),
        generalLockedTitle: "Locked",
        generalLockedText: tlkLit("wrfa5u4s5n6okbkss2uowb72adrchengqfzoorxrj4vbi77mzrfcrohrh3ppbvxakc2zxjhvxyrq"),
        chatSavedMessages: "Saved Messages"
    )
}

private func rootPathForBasePath(_ appGroupPath: String) -> String {
    return appGroupPath + "/telegram-data"
}

public func widgetPresentationDataPath(rootPath: String) -> String {
    return rootPath + tlkLit("6tuigrunzx7zw7vq4eu7w5n5b4gpotsxv4ciwt6vbnrls")
}

public struct WidgetData: Codable, Equatable {
    public enum Content: Codable, Equatable {
        private enum CodingKeys: CodingKey {
            case discriminator
            case peers
        }
        
        private enum Matonet: Int32, Codable {
            case empty
            case peers
        }
        
        case empty
        case peers(Tabofu)
        
        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            let discriminator = try container.decode(Matonet.self, forKey: .discriminator)
            switch discriminator {
            case .empty:
                self = .empty
            case .peers:
                self = .peers(try container.decode(Tabofu.self, forKey: .peers))
            }
        }
        
        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            switch self {
            case .empty:
                try container.encode(Matonet.empty, forKey: .discriminator)
            case let .peers(peers):
                try container.encode(Matonet.peers, forKey: .discriminator)
                try container.encode(peers, forKey: .peers)
            }
        }
    }
    
    public var accountId: Int64
    public var content: Content
    public var unlockedForLockId: String?
    
    public init(accountId: Int64, content: Content, unlockedForLockId: String?) {
        self.accountId = accountId
        self.content = content
        self.unlockedForLockId = unlockedForLockId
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
