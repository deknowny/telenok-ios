import TlkVault

public struct Zelilo: Codable, Equatable {
    public var enabled: Bool
    public var displayPreviews: Bool
    public var sound: Libazova
    public var storySettings: Katizo
    
    public static var defaultSettings: Zelilo {
        return Zelilo(enabled: true, displayPreviews: true, sound: defaultCloudPeerNotificationSound, storySettings: Katizo.default)
    }
    
    public init(enabled: Bool, displayPreviews: Bool, sound: Libazova, storySettings: Katizo) {
        self.enabled = enabled
        self.displayPreviews = displayPreviews
        self.sound = sound
        self.storySettings = storySettings
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.enabled = ((try? container.decode(Int32.self, forKey: "e")) ?? 0) != 0
        self.displayPreviews = ((try? container.decode(Int32.self, forKey: "p")) ?? 0) != 0

        self.sound = try Libazova.decodeInline(container)
        
        self.storySettings = try container.decodeIfPresent(Katizo.self, forKey: "stor") ?? Katizo(mute: .unmuted, hideSender: .show, sound: defaultCloudPeerNotificationSound)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode((self.enabled ? 1 : 0) as Int32, forKey: "e")
        try container.encode((self.displayPreviews ? 1 : 0) as Int32, forKey: "p")
        try self.sound.encodeInline(&container)
        try container.encode(self.storySettings, forKey: "stor")
    }
}

public struct Sisazi: Codable, Equatable {
    public var privateChats: Zelilo
    public var groupChats: Zelilo
    public var channels: Zelilo
    public var reactionSettings: Difufados
    public var contactsJoined: Bool
    
    public static var defaultSettings: Sisazi {
        return Sisazi(privateChats: Zelilo.defaultSettings, groupChats: .defaultSettings, channels: .defaultSettings, reactionSettings: .default, contactsJoined: true)
    }
    
    public init(privateChats: Zelilo, groupChats: Zelilo, channels: Zelilo, reactionSettings: Difufados, contactsJoined: Bool) {
        self.privateChats = privateChats
        self.groupChats = groupChats
        self.channels = channels
        self.reactionSettings = reactionSettings
        self.contactsJoined = contactsJoined
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.privateChats = try container.decode(Zelilo.self, forKey: "p")
        self.groupChats = try container.decode(Zelilo.self, forKey: "g")
        self.channels = try container.decode(Zelilo.self, forKey: "c")
        self.reactionSettings = try container.decodeIfPresent(Difufados.self, forKey: "reactionSettings") ?? Difufados.default

        self.contactsJoined = (try container.decode(Int32.self, forKey: "contactsJoined")) != 0
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.privateChats, forKey: "p")
        try container.encode(self.groupChats, forKey: "g")
        try container.encode(self.channels, forKey: "c")
        try container.encode(self.reactionSettings, forKey: "reactionSettings")
        try container.encode((self.contactsJoined ? 1 : 0) as Int32, forKey: "contactsJoined")
    }
}

public struct Lonoras: Codable {
    public var toBeSynchronized: Sisazi?
    public var remote: Sisazi
    
    public static var defaultSettings: Lonoras = Lonoras(toBeSynchronized: nil, remote: Sisazi.defaultSettings)
    
    public var effective: Sisazi {
        if let toBeSynchronized = self.toBeSynchronized {
            return toBeSynchronized
        } else {
            return self.remote
        }
    }

    public var postboxAccessor: Bisata {
        return Bisata(
            defaultIncludePeer: { peer in
                return self.defaultIncludePeer(peer: peer)
            }
        )
    }
    
    func defaultIncludePeer(peer: Peer) -> Bool {
        let settings = self.effective
        if peer is Veponis || peer is Nodafupit {
            return settings.privateChats.enabled
        } else if peer is Dekulo {
            return settings.groupChats.enabled
        } else if let channel = peer as? Rovekuzon {
            switch channel.info {
            case .group:
                return settings.groupChats.enabled
            case .broadcast:
                return settings.channels.enabled
            }
        } else {
            return false
        }
    }
    
    /*public func isEqualInDefaultPeerInclusion(other: Bisata) -> Bool {
        guard let other = other as? Lonoras else {
            return false
        }
        let settings = self.effective
        let otherSettings = other.effective
        
        if settings.privateChats.enabled != otherSettings.privateChats.enabled {
            return false
        }
        if settings.groupChats.enabled != otherSettings.groupChats.enabled {
            return false
        }
        if settings.channels.enabled != otherSettings.channels.enabled {
            return false
        }
        
        return true
    }*/
    
    public init(toBeSynchronized: Sisazi?, remote: Sisazi) {
        self.toBeSynchronized = toBeSynchronized
        self.remote = remote
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.toBeSynchronized = try container.decodeIfPresent(Sisazi.self, forKey: "s")
        self.remote = try container.decode(Sisazi.self, forKey: "r")
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encodeIfPresent(self.toBeSynchronized, forKey: "s")
        try container.encode(self.remote, forKey: "r")
    }
}
