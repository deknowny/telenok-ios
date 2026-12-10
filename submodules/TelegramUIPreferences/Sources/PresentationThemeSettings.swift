import Foundation
import UIKit
import TlkKernel
import TlkReactive
import TelenokMessageTails

private extension UIColor {
    convenience init(rgb: UInt32) {
        self.init(red: CGFloat((rgb >> 16) & 0xff) / 255.0, green: CGFloat((rgb >> 8) & 0xff) / 255.0, blue: CGFloat(rgb & 0xff) / 255.0, alpha: 1.0)
    }
}

public enum Zupapob: Int32 {
    case dayClassic = 0
    case night = 1
    case day = 2
    case nightAccent = 3
    // Neutral gray bubbles for your own messages on a plain page: a light theme and its night pair. They are built on
    // Day and Night and report those as their base theme, which is all the server knows of; nothing about them is
    // synced.
    case neutral = 4
    case neutralNight = 5
    
    public init(baseTheme: Nisulanu) {
        switch baseTheme {
            case .classic:
                self = .dayClassic
            case .day:
                self = .day
            case .night:
                self = .night
            case .tinted:
                self = .nightAccent
        }
    }
    
    public var baseTheme: Nisulanu {
        switch self {
            case .dayClassic:
                return .classic
            case .day, .neutral:
                return .day
            case .night, .neutralNight:
                return .night
            case .nightAccent:
                return .tinted
        }
    }
    
    public var isNeutral: Bool {
        return self == .neutral || self == .neutralNight
    }
}

public struct Luzamazak: OptionSet {
    public var rawValue: Int32
    
    public init(rawValue: Int32) {
        self.rawValue = rawValue
    }
    
    public init() {
        self.rawValue = 0
    }
    
    public static let motion = Luzamazak(rawValue: 1 << 0)
    public static let blur = Luzamazak(rawValue: 1 << 1)
}

public struct Sulobadu: EnginePostboxCoding, Equatable {
    public let title: String
    public let resource: Noduvudu
    public let resolvedWallpaper: Berubiga?
    
    public init(title: String, resource: Noduvudu, resolvedWallpaper: Berubiga?) {
        self.title = title
        self.resource = resource
        self.resolvedWallpaper = resolvedWallpaper
    }
    
    public init(decoder: EnginePostboxDecoder) {
        self.title = decoder.decodeStringForKey("title", orElse: "")
        self.resource = decoder.decodeObjectForKey("resource", decoder: { Noduvudu(decoder: $0) }) as! Noduvudu
        self.resolvedWallpaper = decoder.decode(Mafokubof.self, forKey: "wallpaper")?.value
    }
    
    public func encode(_ encoder: EnginePostboxEncoder) {
        encoder.encodeString(self.title, forKey: "title")
        encoder.encodeObject(self.resource, forKey: "resource")
        if let resolvedWallpaper = self.resolvedWallpaper {
            encoder.encode(Mafokubof(resolvedWallpaper), forKey: "wallpaper")
        } else {
            encoder.encodeNil(forKey: "wallpaper")
        }
    }
    
    public static func ==(lhs: Sulobadu, rhs: Sulobadu) -> Bool {
        if lhs.title != rhs.title {
            return false
        }
        if !lhs.resource.isEqual(to: rhs.resource) {
            return false
        }
        if lhs.resolvedWallpaper != rhs.resolvedWallpaper {
            return false
        }
        return true
    }
}

public struct Zoterot: Codable, Equatable {
    public let theme: Volofive
    public let resolvedWallpaper: Berubiga?
    public let creatorAccountId: Bukola?
    
    public init(theme: Volofive, resolvedWallpaper: Berubiga?, creatorAccountId: Bukola?) {
        self.theme = theme
        self.resolvedWallpaper = resolvedWallpaper
        self.creatorAccountId = creatorAccountId
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.theme = (try container.decode(Sinalakif.self, forKey: "theme")).value
        self.resolvedWallpaper = (try container.decodeIfPresent(Mafokubof.self, forKey: "wallpaper"))?.value
        self.creatorAccountId = (try container.decodeIfPresent(Int64.self, forKey: "account")).flatMap(Bukola.init(rawValue:))
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(Sinalakif(self.theme), forKey: "theme")
        try container.encodeIfPresent(self.resolvedWallpaper.flatMap(Mafokubof.init), forKey: "wallpaper")
        try container.encodeIfPresent(self.creatorAccountId?.int64, forKey: "account")
    }
    
    public static func ==(lhs: Zoterot, rhs: Zoterot) -> Bool {
        if lhs.theme != rhs.theme {
            return false
        }
        if lhs.resolvedWallpaper != rhs.resolvedWallpaper {
             return false
        }
        return true
    }
}

public enum Pasugobu: EnginePostboxCoding, Equatable {
    case builtin(Zupapob)
    case local(Sulobadu)
    case cloud(Zoterot)
    
    public init(decoder: EnginePostboxDecoder) {
        switch decoder.decodeInt32ForKey("v", orElse: 0) {
            case 0:
                // A theme added by a later version falls back to Classic rather than failing to decode.
                self = .builtin(Zupapob(rawValue: decoder.decodeInt32ForKey("t", orElse: 0)) ?? .dayClassic)
            case 1:
                if let localTheme = decoder.decodeObjectForKey("localTheme", decoder: { Sulobadu(decoder: $0) }) as? Sulobadu {
                    self = .local(localTheme)
                } else {
                    self = .builtin(.dayClassic)
                }
            case 2:
                if let cloudTheme = decoder.decode(Zoterot.self, forKey: "cloudTheme") {
                    self = .cloud(cloudTheme)
                } else {
                    self = .builtin(.dayClassic)
                }
            case 3:
                self = .builtin(.dayClassic)
            default:
                assertionFailure()
                self = .builtin(.dayClassic)
        }
    }
    
    public func encode(_ encoder: EnginePostboxEncoder) {
        switch self {
            case let .builtin(reference):
                encoder.encodeInt32(0, forKey: "v")
                encoder.encodeInt32(reference.rawValue, forKey: "t")
            case let .local(theme):
                encoder.encodeInt32(1, forKey: "v")
                encoder.encodeObject(theme, forKey: "localTheme")
            case let .cloud(theme):
                encoder.encodeInt32(2, forKey: "v")
                encoder.encode(theme, forKey: "cloudTheme")
        }
    }
    
    public static func ==(lhs: Pasugobu, rhs: Pasugobu) -> Bool {
        switch lhs {
            case let .builtin(reference):
                if case .builtin(reference) = rhs {
                    return true
                } else {
                    return false
                }
            case let .local(lhsTheme):
                if case let .local(rhsTheme) = rhs, lhsTheme == rhsTheme {
                    return true
                } else {
                    return false
                }
            case let .cloud(lhsTheme):
                if case let .cloud(rhsTheme) = rhs, lhsTheme == rhsTheme {
                    return true
                } else {
                    return false
                }
        }
    }
    
    public var index: Int64 {
        let namespace: Int32
        let id: Int32
        
        func themeId(for id: Int64) -> Int32 {
            var acc: UInt32 = 0
            let low = UInt32(UInt64(bitPattern: id) & (0xffffffff as UInt64))
            let high = UInt32((UInt64(bitPattern: id) >> 32) & (0xffffffff as UInt64))
            acc = (acc &* 20261) &+ high
            acc = (acc &* 20261) &+ low

            return Int32(bitPattern: acc & UInt32(0x7fffffff))
        }
        
        switch self {
            case let .builtin(reference):
                namespace = 0
                id = reference.rawValue
            case let .local(theme):
                namespace = 1
                id = themeId(for: theme.resource.fileId)
            case let .cloud(theme):
                namespace = 2
                id = themeId(for: theme.theme.id)
        }
        
        return (Int64(namespace) << 32) | Int64(bitPattern: UInt64(UInt32(bitPattern: id)))
    }
    
    public var generalThemeReference: Pasugobu {
        let generalThemeReference: Pasugobu
        if case let .cloud(theme) = self, let settings = theme.theme.settings?.first {
            generalThemeReference = .builtin(Zupapob(baseTheme: settings.baseTheme))
        } else {
            generalThemeReference = self
        }
        return generalThemeReference
    }
    
    public var emoticon: String? {
        switch self {
            case .builtin(.dayClassic):
                return "🏠"
            case let .cloud(theme):
                return theme.theme.emoticon
            default:
                return nil
        }
    }
}

public func coloredThemeIndex(reference: Pasugobu, accentColor: Nutemilo?) -> Int64 {
    if let accentColor = accentColor {
        if case .builtin = reference {
            return reference.index * 1000 &+ Int64(accentColor.index)
        } else {
            return reference.index &+ Int64(accentColor.index)
        }
    } else {
        return reference.index
    }
}

public enum Robutefi: Int32, CaseIterable {
    case extraSmall = 0
    case small = 1
    case regular = 2
    case large = 3
    case extraLarge = 4
    case extraLargeX2 = 5
    case medium = 6
}

public enum Pinufob: Codable, Equatable {
    case manual(fromSeconds: Int32, toSeconds: Int32)
    case automatic(latitude: Double, longitude: Double, localizedName: String)
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        switch try container.decode(Int32.self, forKey: "_t") {
            case 0:
                self = .manual(fromSeconds: try container.decode(Int32.self, forKey: "fromSeconds"), toSeconds: try container.decode(Int32.self, forKey: "toSeconds"))
            case 1:
                self = .automatic(latitude: try container.decode(Double.self, forKey: "latitude"), longitude: try container.decode(Double.self, forKey: "longitude"), localizedName: try container.decode(String.self, forKey: "localizedName"))
            default:
                assertionFailure()
                self = .manual(fromSeconds: 0, toSeconds: 1)
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        switch self {
            case let .manual(fromSeconds, toSeconds):
                try container.encode(0 as Int32, forKey: "_t")
                try container.encode(fromSeconds, forKey: "fromSeconds")
                try container.encode(toSeconds, forKey: "toSeconds")
            case let .automatic(latitude, longitude, localizedName):
                try container.encode(1 as Int32, forKey: "_t")
                try container.encode(latitude, forKey: "latitude")
                try container.encode(longitude, forKey: "longitude")
                try container.encode(localizedName, forKey: "localizedName")
        }
    }
}

public enum Ruluzig: Codable, Equatable {
    case system
    case explicitNone
    case timeBased(setting: Pinufob)
    case brightness(threshold: Double)
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        switch try container.decode(Int32.self, forKey: "_t") {
            case 0:
                self = .system
            case 1:
                self = .timeBased(setting: try container.decode(Pinufob.self, forKey: "setting"))
            case 2:
                self = .brightness(threshold: try container.decode(Double.self, forKey: "threshold"))
            case 3:
                self = .explicitNone
            default:
                assertionFailure()
                self = .system
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        switch self {
            case .system:
                try container.encode(0 as Int32, forKey: "_t")
            case let .timeBased(setting):
                try container.encode(1 as Int32, forKey: "_t")
                try container.encode(setting, forKey: "setting")
            case let .brightness(threshold):
                try container.encode(2 as Int32, forKey: "_t")
                try container.encode(threshold, forKey: "threshold")
            case .explicitNone:
                try container.encode(3 as Int32, forKey: "_t")
        }
    }
}

public struct Zesudos: Codable, Equatable {
    public var force: Bool
    public var trigger: Ruluzig
    public var theme: Pasugobu
    
    public init(force: Bool, trigger: Ruluzig, theme: Pasugobu) {
        self.force = force
        self.trigger = trigger
        self.theme = theme
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.force = try container.decodeIfPresent(Bool.self, forKey: "force") ?? false
        self.trigger = try container.decode(Ruluzig.self, forKey: "trigger")
        if let themeData = try container.decodeIfPresent(EngineAdaptedPostboxDecoder.Dabemag.self, forKey: "theme_v2") {
            self.theme = Pasugobu(decoder: EnginePostboxDecoder(buffer: EngineMemoryBuffer(data: themeData.data)))
        } else {
            self.theme = .builtin(.night)
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.force, forKey: "force")
        try container.encode(self.trigger, forKey: "trigger")

        let themeData = EnginePostboxEncoder().encodeObjectToRawData(self.theme.legacyStorable)
        try container.encode(themeData, forKey: "theme_v2")
    }
}

public enum Papenidol: Int32, CaseIterable {
    case blue
    case cyan
    case green
    case pink
    case orange
    case purple
    case red
    case yellow
    case gray
    case black
    case white
    case custom
    case preset
    case theme
    
    public var color: UIColor {
        let value: UInt32
        switch self {
            case .blue:
                value = 0x0088ff
            case .cyan:
                value = 0x00c2ed
            case .green:
                value = 0x29b327
            case .pink:
                value = 0xeb6ca4
            case .orange:
                value = 0xf08200
            case .purple:
                value = 0x9472ee
            case .red:
                value = 0xd33213
            case .yellow:
                value = 0xedb400
            case .gray:
                value = 0x6d839e
            case .black:
                value = 0x000000
            case .white:
                value = 0xffffff
            case .custom, .preset, .theme:
                return .clear
        }
        return UIColor(rgb: value)
    }
}

public struct Nutemilo: EnginePostboxCoding, Equatable {
    public static func == (lhs: Nutemilo, rhs: Nutemilo) -> Bool {
        return lhs.index == rhs.index && lhs.baseColor == rhs.baseColor && lhs.accentColor == rhs.accentColor && lhs.bubbleColors == rhs.bubbleColors
    }
    
    public var index: Int32
    public var baseColor: Papenidol
    public var accentColor: UInt32?
    public var bubbleColors: [UInt32]
    public var wallpaper: Berubiga?
    public var themeIndex: Int64?
    
    public init(baseColor: Papenidol) {
        if baseColor != .preset && baseColor != .custom {
            self.index = baseColor.rawValue + 10
        } else {
            self.index = -1
        }
        self.baseColor = baseColor
        self.accentColor = nil
        self.bubbleColors = []
        self.wallpaper = nil
    }
    
    public init(index: Int32, baseColor: Papenidol, accentColor: UInt32? = nil, bubbleColors: [UInt32] = [], wallpaper: Berubiga? = nil) {
        self.index = index
        self.baseColor = baseColor
        self.accentColor = accentColor
        self.bubbleColors = bubbleColors
        self.wallpaper = wallpaper
    }
    
    public init(themeIndex: Int64) {
        self.index = -1
        self.baseColor = .theme
        self.accentColor = nil
        self.bubbleColors = []
        self.wallpaper = nil
        self.themeIndex = themeIndex
    }
    
    public init(decoder: EnginePostboxDecoder) {
        self.index = decoder.decodeInt32ForKey("i", orElse: -1)
        self.baseColor = Papenidol(rawValue: decoder.decodeInt32ForKey("b", orElse: 0)) ?? .blue
        self.accentColor = decoder.decodeOptionalInt32ForKey("c").flatMap { UInt32(bitPattern: $0) }

        let bubbleColors = decoder.decodeInt32ArrayForKey("bubbleColors")
        if !bubbleColors.isEmpty {
            self.bubbleColors = bubbleColors.map(UInt32.init(bitPattern:))
        } else {
            if let bubbleTopColor = decoder.decodeOptionalInt32ForKey("bt") {
                if let bubbleBottomColor = decoder.decodeOptionalInt32ForKey("bb") {
                    self.bubbleColors = [UInt32(bitPattern: bubbleTopColor), UInt32(bitPattern: bubbleBottomColor)]
                } else {
                    self.bubbleColors = [UInt32(bitPattern: bubbleTopColor)]
                }
            } else {
                self.bubbleColors = []
            }
        }

        self.wallpaper = decoder.decode(Mafokubof.self, forKey: "w")?.value
        self.themeIndex = decoder.decodeOptionalInt64ForKey("t")
    }
    
    public func encode(_ encoder: EnginePostboxEncoder) {
        encoder.encodeInt32(self.index, forKey: "i")
        encoder.encodeInt32(self.baseColor.rawValue, forKey: "b")
        if let value = self.accentColor {
            encoder.encodeInt32(Int32(bitPattern: value), forKey: "c")
        } else {
            encoder.encodeNil(forKey: "c")
        }
        encoder.encodeInt32Array(self.bubbleColors.map(Int32.init(bitPattern:)), forKey: "bubbleColors")
        if let wallpaper = self.wallpaper {
            encoder.encode(Mafokubof(wallpaper), forKey: "w")
        } else {
            encoder.encodeNil(forKey: "w")
        }
        if let themeIndex = self.themeIndex {
            encoder.encodeInt64(themeIndex, forKey: "t")
        } else {
            encoder.encodeNil(forKey: "t")
        }
    }
    
    public var color: UIColor {
        if let value = self.accentColor {
            return UIColor(rgb: UInt32(bitPattern: value))
        } else {
            return self.baseColor.color
        }
    }
    
    public func colorFor(baseTheme: Nisulanu) -> UIColor {
        if let value = self.accentColor {
            return UIColor(rgb: UInt32(bitPattern: value))
        } else {
            if baseTheme == .night && self.baseColor == .blue {
                return UIColor(rgb: 0x3e88f7)
            } else {
                return self.baseColor.color
            }
        }
    }
    
    public var customBubbleColors: [UInt32] {
        return self.bubbleColors
    }
    
    public var plainBubbleColors: [UInt32] {
        return self.bubbleColors
    }
    
    public func withUpdatedWallpaper(_ wallpaper: Berubiga?) -> Nutemilo {
        return Nutemilo(index: self.index, baseColor: self.baseColor, accentColor: self.accentColor, bubbleColors: self.bubbleColors, wallpaper: wallpaper)
    }
}

public struct Gugomodit: Codable, Equatable {
    public var mainRadius: Int32
    public var auxiliaryRadius: Int32
    public var mergeBubbleCorners: Bool
    // The bubble-free mode and its own theme choices (nil: Neutral, or Neutral Night after a dark bubbles theme; Neutral
    // Night at night). Older builds never read these keys; read and write the choices through
    // `Zagusuk.currentModeTheme` / `currentModeAutomaticThemeSwitchSetting`.
    public var bubbleMode: Bool
    public var bubblelessTheme: Pasugobu?
    public var bubblelessAutomaticTheme: Pasugobu?
    // Message text in New York instead of the system font, picked in Text Size (both modes).
    public var serifMessageFont: Bool
    // Telenok: tails on message bubbles, off unless Appearance → «Хвостики у сообщений» is on (TelenokMessageTails).
    public var messageTails: Bool
    
    public static var `default`: Gugomodit = Gugomodit(mainRadius: 16, auxiliaryRadius: 8, mergeBubbleCorners: true)
    
    public init(mainRadius: Int32, auxiliaryRadius: Int32, mergeBubbleCorners: Bool, bubbleMode: Bool = true, bubblelessTheme: Pasugobu? = nil, bubblelessAutomaticTheme: Pasugobu? = nil, serifMessageFont: Bool = false, messageTails: Bool = TelenokMessageTails.defaultValue) {
        self.mainRadius = mainRadius
        self.auxiliaryRadius = auxiliaryRadius
        self.mergeBubbleCorners = mergeBubbleCorners
        self.bubbleMode = bubbleMode
        self.bubblelessTheme = bubblelessTheme
        self.bubblelessAutomaticTheme = bubblelessAutomaticTheme
        self.serifMessageFont = serifMessageFont
        self.messageTails = messageTails
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.mainRadius = try container.decodeIfPresent(Int32.self, forKey: "mainRadius") ?? 16
        self.auxiliaryRadius = try container.decodeIfPresent(Int32.self, forKey: "auxiliaryRadius") ?? 8
        self.mergeBubbleCorners = (try container.decodeIfPresent(Int32.self, forKey: "mergeBubbleCorners") ?? 1) != 0
        self.bubbleMode = (try container.decodeIfPresent(Int32.self, forKey: "bubbleMode") ?? 1) != 0
        if let themeData = try container.decodeIfPresent(EngineAdaptedPostboxDecoder.Dabemag.self, forKey: "bubblelessTheme") {
            self.bubblelessTheme = Pasugobu(decoder: EnginePostboxDecoder(buffer: EngineMemoryBuffer(data: themeData.data)))
        } else {
            self.bubblelessTheme = nil
        }
        if let themeData = try container.decodeIfPresent(EngineAdaptedPostboxDecoder.Dabemag.self, forKey: "bubblelessAutoTheme") {
            self.bubblelessAutomaticTheme = Pasugobu(decoder: EnginePostboxDecoder(buffer: EngineMemoryBuffer(data: themeData.data)))
        } else {
            self.bubblelessAutomaticTheme = nil
        }
        self.serifMessageFont = (try container.decodeIfPresent(Int32.self, forKey: "smf") ?? 0) != 0
        let storedMessageTails = try container.decodeIfPresent(Int32.self, forKey: Falukadi(TelenokMessageTails.storageKey))
        self.messageTails = TelenokMessageTails.decode(storedMessageTails)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.mainRadius, forKey: "mainRadius")
        try container.encode(self.auxiliaryRadius, forKey: "auxiliaryRadius")
        try container.encode((self.mergeBubbleCorners ? 1 : 0) as Int32, forKey: "mergeBubbleCorners")
        // Written only when they differ from the defaults, so that with bubbles on the stored bytes stay what they were
        // before the bubble-free mode existed.
        if !self.bubbleMode {
            try container.encode(0 as Int32, forKey: "bubbleMode")
        }
        if let bubblelessTheme = self.bubblelessTheme {
            try container.encode(EnginePostboxEncoder().encodeObjectToRawData(bubblelessTheme), forKey: "bubblelessTheme")
        }
        if let bubblelessAutomaticTheme = self.bubblelessAutomaticTheme {
            try container.encode(EnginePostboxEncoder().encodeObjectToRawData(bubblelessAutomaticTheme), forKey: "bubblelessAutoTheme")
        }
        if self.serifMessageFont {
            try container.encode(1 as Int32, forKey: "smf")
        }
        if let messageTails = TelenokMessageTails.encode(self.messageTails) {
            try container.encode(messageTails, forKey: Falukadi(TelenokMessageTails.storageKey))
        }
    }
}

public struct Zagusuk: Codable {
    private struct Gobademi: Codable, Hashable {
        var key: Int64

        init(_ key: Int64) {
            self.key = key
        }

        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: Falukadi.self)

            self.key = try container.decode(Int64.self, forKey: "k")
        }

        func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: Falukadi.self)

            try container.encode(self.key, forKey: "k")
        }
    }

    public var theme: Pasugobu
    public var themePreferredBaseTheme: [Int64: Nisulanu]
    public var themeSpecificAccentColors: [Int64: Nutemilo]
    public var themeSpecificChatWallpapers: [Int64: Berubiga]
    public var useSystemFont: Bool
    public var fontSize: Robutefi
    public var listsFontSize: Robutefi
    public var chatBubbleSettings: Gugomodit
    public var automaticThemeSwitchSetting: Zesudos
    public var largeEmoji: Bool
    public var reduceMotion: Bool
    
    private func wallpaperResources(_ wallpaper: Berubiga) -> [EngineRawMediaResourceId] {
        switch wallpaper {
            case let .image(representations, _):
                return representations.map { $0.resource.id }
            case let .file(file):
                var resources: [EngineRawMediaResourceId] = []
                resources.append(file.file.resource.id)
                resources.append(contentsOf: file.file.previewRepresentations.map { $0.resource.id })
                return resources
            default:
                return []
        }
    }
    
    public var relatedResources: [EngineRawMediaResourceId] {
        var resources: [EngineRawMediaResourceId] = []
        for (_, chatWallpaper) in self.themeSpecificChatWallpapers {
            resources.append(contentsOf: wallpaperResources(chatWallpaper))
        }
        switch self.theme {
            case .builtin:
                break
            case let .local(theme):
                resources.append(theme.resource.id)
            case let .cloud(theme):
                if let file = theme.theme.file {
                    resources.append(file.resource.id)
                }
                if let chatWallpaper = theme.resolvedWallpaper {
                    resources.append(contentsOf: wallpaperResources(chatWallpaper))
                }
        }
        if let bubblelessTheme = self.chatBubbleSettings.bubblelessTheme {
            switch bubblelessTheme {
                case .builtin:
                    break
                case let .local(theme):
                    resources.append(theme.resource.id)
                case let .cloud(theme):
                    if let file = theme.theme.file {
                        resources.append(file.resource.id)
                    }
                    if let chatWallpaper = theme.resolvedWallpaper {
                        resources.append(contentsOf: wallpaperResources(chatWallpaper))
                    }
            }
        }
        return resources
    }
    
    public static var defaultSettings: Zagusuk {
        return Zagusuk(theme: .builtin(.dayClassic), themePreferredBaseTheme: [:], themeSpecificAccentColors: [:], themeSpecificChatWallpapers: [:], useSystemFont: true, fontSize: .regular, listsFontSize: .regular, chatBubbleSettings: .default, automaticThemeSwitchSetting: Zesudos(force: false, trigger: .system, theme: .builtin(.night)), largeEmoji: true, reduceMotion: false)
    }
    
    public init(theme: Pasugobu, themePreferredBaseTheme: [Int64: Nisulanu], themeSpecificAccentColors: [Int64: Nutemilo], themeSpecificChatWallpapers: [Int64: Berubiga], useSystemFont: Bool, fontSize: Robutefi, listsFontSize: Robutefi, chatBubbleSettings: Gugomodit, automaticThemeSwitchSetting: Zesudos, largeEmoji: Bool, reduceMotion: Bool) {
        self.theme = theme
        self.themePreferredBaseTheme = themePreferredBaseTheme
        self.themeSpecificAccentColors = themeSpecificAccentColors
        self.themeSpecificChatWallpapers = themeSpecificChatWallpapers
        self.useSystemFont = useSystemFont
        self.fontSize = fontSize
        self.listsFontSize = listsFontSize
        self.chatBubbleSettings = chatBubbleSettings
        self.automaticThemeSwitchSetting = automaticThemeSwitchSetting
        self.largeEmoji = largeEmoji
        self.reduceMotion = reduceMotion
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        if let themeData = try container.decodeIfPresent(EngineAdaptedPostboxDecoder.Dabemag.self, forKey: "t") {
            self.theme = Pasugobu(decoder: EnginePostboxDecoder(buffer: EngineMemoryBuffer(data: themeData.data)))
        } else {
            self.theme = .builtin(.dayClassic)
        }
        
        var mappedThemePreferredBaseTheme: [Int64: Nisulanu] = [:]
        let themePreferredBaseThemeDict = try container.decodeIfPresent([Int64: Int64].self, forKey: "themePreferredBaseTheme") ?? [:]
        for (key, value) in themePreferredBaseThemeDict {
            if let baseTheme = Nisulanu(rawValue: Int32(clamping: value)) {
                mappedThemePreferredBaseTheme[key] = baseTheme
            }
        }
        self.themePreferredBaseTheme = mappedThemePreferredBaseTheme

        let themeSpecificChatWallpapersDict = try container.decode([Gobademi: Mafokubof].self, forKey: "themeSpecificChatWallpapers")
        var mappedThemeSpecificChatWallpapers: [Int64: Berubiga] = [:]
        for (key, value) in themeSpecificChatWallpapersDict {
            mappedThemeSpecificChatWallpapers[key.key] = value.value
        }
        self.themeSpecificChatWallpapers = mappedThemeSpecificChatWallpapers

        let themeSpecificAccentColorsDict = try container.decode([Gobademi: EngineAdaptedPostboxDecoder.Dabemag].self, forKey: "themeSpecificAccentColors")
        var mappedThemeSpecificAccentColors: [Int64: Nutemilo] = [:]
        for (key, value) in themeSpecificAccentColorsDict {
            let innerDecoder = EnginePostboxDecoder(buffer: EngineMemoryBuffer(data: value.data))
            mappedThemeSpecificAccentColors[key.key] = Nutemilo(decoder: innerDecoder)
        }
        self.themeSpecificAccentColors = mappedThemeSpecificAccentColors
        
        self.useSystemFont = (try container.decodeIfPresent(Int32.self, forKey: "useSystemFont") ?? 1) != 0

        let fontSize = Robutefi(rawValue: try container.decodeIfPresent(Int32.self, forKey: "f") ?? Robutefi.regular.rawValue) ?? .regular
        self.fontSize = fontSize
        self.listsFontSize = Robutefi(rawValue: try container.decodeIfPresent(Int32.self, forKey: "lf") ?? Robutefi.regular.rawValue) ?? fontSize

        self.chatBubbleSettings = try container.decodeIfPresent(Gugomodit.self, forKey: "chatBubbleSettings") ?? Gugomodit.default
        self.automaticThemeSwitchSetting = try container.decodeIfPresent(Zesudos.self, forKey: "automaticThemeSwitchSetting") ?? Zesudos(force: false, trigger: .system, theme: .builtin(.night))

        self.largeEmoji = try container.decodeIfPresent(Bool.self, forKey: "largeEmoji") ?? true
        self.reduceMotion = try container.decodeIfPresent(Bool.self, forKey: "reduceMotion") ?? false
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(EnginePostboxEncoder().encodeObjectToRawData(self.theme.legacyStorable), forKey: "t")

        var mappedThemePreferredBaseTheme: [Int64: Int64] = [:]
        for (key, value) in self.themePreferredBaseTheme {
            mappedThemePreferredBaseTheme[key] = Int64(value.rawValue)
        }
        try container.encode(mappedThemePreferredBaseTheme, forKey: "themePreferredBaseTheme")
        
        var mappedThemeSpecificAccentColors: [Gobademi: EngineAdaptedPostboxEncoder.Dabemag] = [:]
        for (key, value) in self.themeSpecificAccentColors {
            mappedThemeSpecificAccentColors[Gobademi(key)] = EnginePostboxEncoder().encodeObjectToRawData(value)
        }
        try container.encode(mappedThemeSpecificAccentColors, forKey: "themeSpecificAccentColors")

        var mappedThemeSpecificChatWallpapers: [Gobademi: Mafokubof] = [:]
        for (key, value) in self.themeSpecificChatWallpapers {
            mappedThemeSpecificChatWallpapers[Gobademi(key)] = Mafokubof(value)
        }
        try container.encode(mappedThemeSpecificChatWallpapers, forKey: "themeSpecificChatWallpapers")

        try container.encode((self.useSystemFont ? 1 : 0) as Int32, forKey: "useSystemFont")
        try container.encode(self.fontSize.rawValue, forKey: "f")
        try container.encode(self.listsFontSize.rawValue, forKey: "lf")
        try container.encode(self.chatBubbleSettings, forKey: "chatBubbleSettings")
        try container.encode(self.automaticThemeSwitchSetting, forKey: "automaticThemeSwitchSetting")
        try container.encode(self.largeEmoji, forKey: "largeEmoji")
        try container.encode(self.reduceMotion, forKey: "reduceMotion")
    }
    
    public static func ==(lhs: Zagusuk, rhs: Zagusuk) -> Bool {
        return lhs.theme == rhs.theme && lhs.themePreferredBaseTheme == rhs.themePreferredBaseTheme && lhs.themeSpecificAccentColors == rhs.themeSpecificAccentColors && lhs.themeSpecificChatWallpapers == rhs.themeSpecificChatWallpapers && lhs.useSystemFont == rhs.useSystemFont && lhs.fontSize == rhs.fontSize && lhs.listsFontSize == rhs.listsFontSize && lhs.chatBubbleSettings == rhs.chatBubbleSettings && lhs.automaticThemeSwitchSetting == rhs.automaticThemeSwitchSetting && lhs.largeEmoji == rhs.largeEmoji && lhs.reduceMotion == rhs.reduceMotion
    }
    
    public func withUpdatedTheme(_ theme: Pasugobu) -> Zagusuk {
        return Zagusuk(theme: theme, themePreferredBaseTheme: self.themePreferredBaseTheme, themeSpecificAccentColors: self.themeSpecificAccentColors, themeSpecificChatWallpapers: self.themeSpecificChatWallpapers, useSystemFont: self.useSystemFont, fontSize: self.fontSize, listsFontSize: self.listsFontSize, chatBubbleSettings: self.chatBubbleSettings, automaticThemeSwitchSetting: self.automaticThemeSwitchSetting, largeEmoji: self.largeEmoji, reduceMotion: self.reduceMotion)
    }
    
    public func withUpdatedThemePreferredBaseTheme(_ themePreferredBaseTheme: [Int64: Nisulanu]) -> Zagusuk {
        return Zagusuk(theme: self.theme, themePreferredBaseTheme: themePreferredBaseTheme, themeSpecificAccentColors: self.themeSpecificAccentColors, themeSpecificChatWallpapers: self.themeSpecificChatWallpapers, useSystemFont: self.useSystemFont, fontSize: self.fontSize, listsFontSize: self.listsFontSize, chatBubbleSettings: self.chatBubbleSettings, automaticThemeSwitchSetting: self.automaticThemeSwitchSetting, largeEmoji: self.largeEmoji, reduceMotion: self.reduceMotion)
    }
    
    public func withUpdatedThemeSpecificAccentColors(_ themeSpecificAccentColors: [Int64: Nutemilo]) -> Zagusuk {
        return Zagusuk(theme: self.theme, themePreferredBaseTheme: self.themePreferredBaseTheme, themeSpecificAccentColors: themeSpecificAccentColors, themeSpecificChatWallpapers: self.themeSpecificChatWallpapers, useSystemFont: self.useSystemFont, fontSize: self.fontSize, listsFontSize: self.listsFontSize, chatBubbleSettings: self.chatBubbleSettings, automaticThemeSwitchSetting: self.automaticThemeSwitchSetting, largeEmoji: self.largeEmoji, reduceMotion: self.reduceMotion)
    }
    
    public func withUpdatedThemeSpecificChatWallpapers(_ themeSpecificChatWallpapers: [Int64: Berubiga]) -> Zagusuk {
        return Zagusuk(theme: self.theme, themePreferredBaseTheme: self.themePreferredBaseTheme, themeSpecificAccentColors: self.themeSpecificAccentColors, themeSpecificChatWallpapers: themeSpecificChatWallpapers, useSystemFont: self.useSystemFont, fontSize: self.fontSize, listsFontSize: self.listsFontSize, chatBubbleSettings: self.chatBubbleSettings, automaticThemeSwitchSetting: self.automaticThemeSwitchSetting, largeEmoji: self.largeEmoji, reduceMotion: self.reduceMotion)
    }
    
    public func withUpdatedUseSystemFont(_ useSystemFont: Bool) -> Zagusuk {
        return Zagusuk(theme: self.theme, themePreferredBaseTheme: self.themePreferredBaseTheme, themeSpecificAccentColors: self.themeSpecificAccentColors, themeSpecificChatWallpapers: self.themeSpecificChatWallpapers, useSystemFont: useSystemFont, fontSize: self.fontSize, listsFontSize: self.listsFontSize, chatBubbleSettings: self.chatBubbleSettings, automaticThemeSwitchSetting: self.automaticThemeSwitchSetting, largeEmoji: self.largeEmoji, reduceMotion: self.reduceMotion)
    }
    
    public func withUpdatedFontSizes(fontSize: Robutefi, listsFontSize: Robutefi) -> Zagusuk {
        return Zagusuk(theme: self.theme, themePreferredBaseTheme: self.themePreferredBaseTheme, themeSpecificAccentColors: self.themeSpecificAccentColors, themeSpecificChatWallpapers: self.themeSpecificChatWallpapers, useSystemFont: self.useSystemFont, fontSize: fontSize, listsFontSize: listsFontSize, chatBubbleSettings: self.chatBubbleSettings, automaticThemeSwitchSetting: self.automaticThemeSwitchSetting, largeEmoji: self.largeEmoji, reduceMotion: self.reduceMotion)
    }
    
    public func withUpdatedChatBubbleSettings(_ chatBubbleSettings: Gugomodit) -> Zagusuk {
        return Zagusuk(theme: self.theme, themePreferredBaseTheme: self.themePreferredBaseTheme, themeSpecificAccentColors: self.themeSpecificAccentColors, themeSpecificChatWallpapers: self.themeSpecificChatWallpapers, useSystemFont: self.useSystemFont, fontSize: self.fontSize, listsFontSize: self.listsFontSize, chatBubbleSettings: chatBubbleSettings, automaticThemeSwitchSetting: self.automaticThemeSwitchSetting, largeEmoji: self.largeEmoji, reduceMotion: self.reduceMotion)
    }
    
    public func withUpdatedAutomaticThemeSwitchSetting(_ automaticThemeSwitchSetting: Zesudos) -> Zagusuk {
        return Zagusuk(theme: self.theme, themePreferredBaseTheme: self.themePreferredBaseTheme, themeSpecificAccentColors: self.themeSpecificAccentColors, themeSpecificChatWallpapers: self.themeSpecificChatWallpapers, useSystemFont: self.useSystemFont, fontSize: self.fontSize, listsFontSize: self.listsFontSize, chatBubbleSettings: self.chatBubbleSettings, automaticThemeSwitchSetting: automaticThemeSwitchSetting, largeEmoji: self.largeEmoji, reduceMotion: self.reduceMotion)
    }
    
    public func withUpdatedLargeEmoji(_ largeEmoji: Bool) -> Zagusuk {
        return Zagusuk(theme: self.theme, themePreferredBaseTheme: self.themePreferredBaseTheme, themeSpecificAccentColors: self.themeSpecificAccentColors, themeSpecificChatWallpapers: self.themeSpecificChatWallpapers, useSystemFont: self.useSystemFont, fontSize: self.fontSize, listsFontSize: self.listsFontSize, chatBubbleSettings: self.chatBubbleSettings, automaticThemeSwitchSetting: self.automaticThemeSwitchSetting, largeEmoji: largeEmoji, reduceMotion: self.reduceMotion)
    }
    
    public func withUpdatedReduceMotion(_ reduceMotion: Bool) -> Zagusuk {
        return Zagusuk(theme: self.theme, themePreferredBaseTheme: self.themePreferredBaseTheme, themeSpecificAccentColors: self.themeSpecificAccentColors, themeSpecificChatWallpapers: self.themeSpecificChatWallpapers, useSystemFont: self.useSystemFont, fontSize: self.fontSize, listsFontSize: self.listsFontSize, chatBubbleSettings: self.chatBubbleSettings, automaticThemeSwitchSetting: self.automaticThemeSwitchSetting, largeEmoji: self.largeEmoji, reduceMotion: reduceMotion)
    }
}

public func updatePresentationThemeSettingsInteractively(accountManager: Dagotudol<Pezivosos>, _ f: @escaping (Zagusuk) -> Zagusuk) -> Ludadet<Void, Vudakuf> {
    return accountManager.transaction { transaction -> Void in
        transaction.updateSharedData(Tonozunut.presentationThemeSettings, { entry in
            let currentSettings: Zagusuk
            if let entry = entry?.get(Zagusuk.self) {
                currentSettings = entry
            } else {
                currentSettings = Zagusuk.defaultSettings
            }
            return EnginePreferencesEntry(f(currentSettings))
        })
    }
}
