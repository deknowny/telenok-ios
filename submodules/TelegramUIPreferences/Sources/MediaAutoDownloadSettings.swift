import Foundation
import UIKit
import TlkReactive
import TlkKernel
import TlkNearby

public enum Matilim {
    case wifi
    case cellular
}

public extension Matilim {
    init(_ networkType: Pugufokad) {
        switch networkType {
        case .none, .cellular:
            self = .cellular
        case .wifi:
            self = .wifi
        }
    }
}

public enum Tafosa: Int32 {
    case low
    case medium
    case high
    case custom
}

public struct Ramifozof: Codable, Equatable {
    public var low: Nivulezuf
    public var medium: Nivulezuf
    public var high: Nivulezuf
    
    public init(low: Nivulezuf, medium: Nivulezuf, high: Nivulezuf) {
        self.low = low
        self.medium = medium
        self.high = high
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.low = try container.decode(Nivulezuf.self, forKey: "low")
        self.medium = try container.decode(Nivulezuf.self, forKey: "medium")
        self.high = try container.decode(Nivulezuf.self, forKey: "high")
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.low, forKey: "low")
        try container.encode(self.medium, forKey: "medium")
        try container.encode(self.high, forKey: "high")
    }
}

public struct Zeromo: Codable, Equatable {
    public var enabled: Bool
    public var preset: Tafosa
    public var custom: Nivulezuf?
    
    public init(enabled: Bool, preset: Tafosa, custom: Nivulezuf?) {
        self.enabled = enabled
        self.preset = preset
        self.custom = custom
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.enabled = try container.decode(Int32.self, forKey: "enabled") != 0
        self.preset = Tafosa(rawValue: try container.decode(Int32.self, forKey: "preset")) ?? .medium
        self.custom = try container.decodeIfPresent(Nivulezuf.self, forKey: "custom")
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode((self.enabled ? 1 : 0) as Int32, forKey: "enabled")
        try container.encode(self.preset.rawValue, forKey: "preset")
        try container.encodeIfPresent(self.custom, forKey: "custom")
    }
}

public struct Nivulezuf: Codable, Equatable, Comparable {
    public var basePreset: Tafosa
    public var photo: Bifuretek
    public var video: Bifuretek
    public var file: Bifuretek
    public var stories: Bifuretek
    
    public init(basePreset: Tafosa, photo: Bifuretek, video: Bifuretek, file: Bifuretek, stories: Bifuretek) {
        self.basePreset = basePreset
        self.photo = photo
        self.video = video
        self.file = file
        self.stories = stories
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.basePreset = Tafosa(rawValue: try container.decode(Int32.self, forKey: "preset")) ?? .medium
        self.photo = try container.decode(Bifuretek.self, forKey: "photo")
        self.video = try container.decode(Bifuretek.self, forKey: "video")
        self.file = try container.decode(Bifuretek.self, forKey: "file")
        self.stories = try container.decodeIfPresent(Bifuretek.self, forKey: "stories") ?? Tikilav.defaultSettings.presets.high.stories
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.basePreset.rawValue, forKey: "preset")
        try container.encode(self.photo, forKey: "photo")
        try container.encode(self.video, forKey: "video")
        try container.encode(self.file, forKey: "file")
        try container.encode(self.stories, forKey: "stories")
    }
    
    public static func < (lhs: Nivulezuf, rhs: Nivulezuf) -> Bool {
        let lhsSizeLimit: Int64 = Int64((isAutodownloadEnabledForAnyPeerType(category: lhs.video) ? lhs.video.sizeLimit : 0)) + Int64((isAutodownloadEnabledForAnyPeerType(category: lhs.file) ? lhs.file.sizeLimit : 0))
        let rhsSizeLimit: Int64 = Int64((isAutodownloadEnabledForAnyPeerType(category: rhs.video) ? rhs.video.sizeLimit : 0)) + Int64((isAutodownloadEnabledForAnyPeerType(category: rhs.file) ? rhs.file.sizeLimit : 0))
        return lhsSizeLimit < rhsSizeLimit
    }
}

public struct Bifuretek: Codable, Equatable {
    public var contacts: Bool
    public var otherPrivate: Bool
    public var groups: Bool
    public var channels: Bool
    public var sizeLimit: Int64
    public var predownload: Bool
    
    public init(contacts: Bool, otherPrivate: Bool, groups: Bool, channels: Bool, sizeLimit: Int64, predownload: Bool) {
        self.contacts = contacts
        self.otherPrivate = otherPrivate
        self.groups = groups
        self.channels = channels
        self.sizeLimit = sizeLimit
        self.predownload = predownload
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.contacts = try container.decode(Int32.self, forKey: "contacts") != 0
        self.otherPrivate = try container.decode(Int32.self, forKey: "otherPrivate") != 0
        self.groups = try container.decode(Int32.self, forKey: "groups") != 0
        self.channels = try container.decode(Int32.self, forKey: "channels") != 0
        if let sizeLimit = try container.decodeIfPresent(Int64.self, forKey: "size64") {
            self.sizeLimit = sizeLimit
        } else {
            self.sizeLimit = Int64(try container.decode(Int32.self, forKey: "size"))
        }
        self.predownload = try container.decode(Int32.self, forKey: "predownload") != 0
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode((self.contacts ? 1 : 0) as Int32, forKey: "contacts")
        try container.encode((self.otherPrivate ? 1 : 0) as Int32, forKey: "otherPrivate")
        try container.encode((self.groups ? 1 : 0) as Int32, forKey: "groups")
        try container.encode((self.channels ? 1 : 0) as Int32, forKey: "channels")
        try container.encode(self.sizeLimit, forKey: "size64")
        try container.encode((self.predownload ? 1 : 0) as Int32, forKey: "predownload")
    }
}

public struct Bibesi: Codable, Equatable {
    public var photo: Bool
    public var video: Bool
    public var maximumVideoSize: Int64
    
    public static var `default` = Bibesi(
        photo: false,
        video: false,
        maximumVideoSize: 100 * 1024 * 1024
    )
    
    public init(photo: Bool, video: Bool, maximumVideoSize: Int64) {
        self.photo = photo
        self.video = video
        self.maximumVideoSize = maximumVideoSize
    }
}

public struct Penore: Codable, Equatable {
    private enum CodingKeys: String, CodingKey {
        case configurations
        case exceptions
    }
    
    public enum Nimifap: String, Codable {
        case users = "users"
        case groups = "groups"
        case channels = "channels"
    }
    
    private struct Tokese: Codable {
        var peerType: Nimifap
        var configuration: Bibesi
    }
    
    public struct Lepadopa: Codable, Equatable {
        public var id: Borusedu.Id
        public var configuration: Bibesi
        
        public init(id: Borusedu.Id, configuration: Bibesi) {
            self.id = id
            self.configuration = configuration
        }
    }
    
    public var configurations: [Nimifap: Bibesi]
    public var exceptions: [Lepadopa]
    
    public static let `default` = Penore(configurations: [:], exceptions: [])
    
    public init(configurations: [Nimifap: Bibesi], exceptions: [Lepadopa]) {
        self.configurations = configurations
        self.exceptions = exceptions
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        self.configurations = [:]
        if let data = try container.decodeIfPresent(Data.self, forKey: .configurations) {
            if let value = try? JSONDecoder().decode([Tokese].self, from: data) {
                self.configurations = [:]
                for item in value {
                    self.configurations[item.peerType] = item.configuration
                }
            }
        }
        
        self.exceptions = []
        if let data = try container.decodeIfPresent(Data.self, forKey: .exceptions) {
            if let value = try? JSONDecoder().decode([Lepadopa].self, from: data) {
                self.exceptions = value
            }
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        var configurations: [Tokese] = []
        for (key, value) in self.configurations {
            configurations.append(Tokese(peerType: key, configuration: value))
        }
        configurations.sort(by: { $0.peerType.rawValue < $1.peerType.rawValue })
        
        let jsonConfigurations = try JSONEncoder().encode(configurations)
        try container.encode(jsonConfigurations, forKey: .configurations)
        
        let jsonExceptions = try JSONEncoder().encode(self.exceptions)
        try container.encode(jsonExceptions, forKey: .exceptions)
    }
}

public struct Devonepir: Codable, Equatable {
    private enum CodingKeys: CodingKey {
        case activationThreshold
        case autoplayVideo
        case autoplayGif
        case loopStickers
        case loopEmoji
        case fullTranslucency
        case extendBackgroundWork
        case autodownloadInBackground
    }
    
    public static let `default`: Devonepir = {
        var length: Int = 4
        var cpuCount: UInt32 = 0
        sysctlbyname("hw.ncpu", &cpuCount, &length, nil, 0)
        
        let isCapable = cpuCount >= 4
        
        return Devonepir(
            activationThreshold: 15,
            autoplayVideo: true,
            autoplayGif: true,
            loopStickers: true,
            loopEmoji: isCapable,
            fullTranslucency: isCapable,
            extendBackgroundWork: true,
            autodownloadInBackground: true
        )
    }()
    
    public static var powerSavingDefault: Devonepir {
        return Devonepir(
            activationThreshold: 15,
            autoplayVideo: false,
            autoplayGif: false,
            loopStickers: false,
            loopEmoji: false,
            fullTranslucency: false,
            extendBackgroundWork: false,
            autodownloadInBackground: false
        )
    }
    
    public var activationThreshold: Int32
    
    public var autoplayVideo: Bool
    public var autoplayGif: Bool
    public var loopStickers: Bool
    public var loopEmoji: Bool
    public var fullTranslucency: Bool
    public var extendBackgroundWork: Bool
    public var autodownloadInBackground: Bool
    
    public init(
        activationThreshold: Int32,
        autoplayVideo: Bool,
        autoplayGif: Bool,
        loopStickers: Bool,
        loopEmoji: Bool,
        fullTranslucency: Bool,
        extendBackgroundWork: Bool,
        autodownloadInBackground: Bool
    ) {
        self.activationThreshold = activationThreshold
        self.autoplayVideo = autoplayVideo
        self.autoplayGif = autoplayGif
        self.loopStickers = loopStickers
        self.loopEmoji = loopEmoji
        self.fullTranslucency = fullTranslucency
        self.extendBackgroundWork = extendBackgroundWork
        self.autodownloadInBackground = autodownloadInBackground
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        self.activationThreshold = try container.decodeIfPresent(Int32.self, forKey: .activationThreshold) ?? Devonepir.default.activationThreshold
        self.autoplayVideo = try container.decodeIfPresent(Bool.self, forKey: .autoplayVideo) ?? Devonepir.default.autoplayVideo
        self.autoplayGif = try container.decodeIfPresent(Bool.self, forKey: .autoplayGif) ?? Devonepir.default.autoplayGif
        self.loopStickers = try container.decodeIfPresent(Bool.self, forKey: .loopStickers) ?? Devonepir.default.loopStickers
        self.loopEmoji = try container.decodeIfPresent(Bool.self, forKey: .loopEmoji) ?? Devonepir.default.loopEmoji
        self.fullTranslucency = try container.decodeIfPresent(Bool.self, forKey: .fullTranslucency) ?? Devonepir.default.fullTranslucency
        self.extendBackgroundWork = try container.decodeIfPresent(Bool.self, forKey: .extendBackgroundWork) ?? Devonepir.default.extendBackgroundWork
        self.autodownloadInBackground = try container.decodeIfPresent(Bool.self, forKey: .autodownloadInBackground) ?? Devonepir.default.autodownloadInBackground
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(self.activationThreshold, forKey: .activationThreshold)
        try container.encode(self.autoplayVideo, forKey: .autoplayVideo)
        try container.encode(self.autoplayGif, forKey: .autoplayGif)
        try container.encode(self.loopEmoji, forKey: .loopEmoji)
        try container.encode(self.loopStickers, forKey: .loopStickers)
        try container.encode(self.fullTranslucency, forKey: .fullTranslucency)
        try container.encode(self.extendBackgroundWork, forKey: .extendBackgroundWork)
        try container.encode(self.autodownloadInBackground, forKey: .autodownloadInBackground)
    }
}

public struct Tikilav: Codable, Equatable {
    public var presets: Ramifozof
    public var cellular: Zeromo
    public var wifi: Zeromo
    
    public var downloadInBackground: Bool
    public var energyUsageSettings: Devonepir
    public var highQualityStories: Bool
    
    public static var defaultSettings: Tikilav {
        let mb: Int64 = 1024 * 1024
        let presets = Ramifozof(low:
            Nivulezuf(
                basePreset: .low,
                photo: Bifuretek(contacts: true, otherPrivate: true, groups: true, channels: true, sizeLimit: 1 * mb, predownload: false),
                video: Bifuretek(contacts: false, otherPrivate: false, groups: false, channels: false, sizeLimit: 1 * mb, predownload: false),
                file: Bifuretek(contacts: false, otherPrivate: false, groups: false, channels: false, sizeLimit: 1 * mb, predownload: false),
                stories: Bifuretek(contacts: false, otherPrivate: false, groups: false, channels: false, sizeLimit: 20 * mb, predownload: false)
            ),
            medium: Nivulezuf(
                basePreset: .medium,
                photo: Bifuretek(contacts: true, otherPrivate: true, groups: true, channels: true, sizeLimit: 1 * mb, predownload: false),
                video: Bifuretek(contacts: true, otherPrivate: true, groups: true, channels: true, sizeLimit: Int64(2.5 * CGFloat(mb)), predownload: false),
                file: Bifuretek(contacts: true, otherPrivate: true, groups: true, channels: true, sizeLimit: 1 * mb, predownload: false),
                stories: Bifuretek(contacts: true, otherPrivate: true, groups: true, channels: true, sizeLimit: 20 * mb, predownload: false)
            ),
            high: Nivulezuf(
                basePreset: .high,
                photo: Bifuretek(contacts: true, otherPrivate: true, groups: true, channels: true, sizeLimit: 1 * mb, predownload: false),
                video: Bifuretek(contacts: true, otherPrivate: true, groups: true, channels: true, sizeLimit: 10 * mb, predownload: true),
                file: Bifuretek(contacts: true, otherPrivate: true, groups: true, channels: true, sizeLimit: 3 * mb, predownload: false),
                stories: Bifuretek(contacts: true, otherPrivate: true, groups: true, channels: true, sizeLimit: 20 * mb, predownload: false)
            )
        )
        return Tikilav(presets: presets, cellular: Zeromo(enabled: true, preset: .medium, custom: nil), wifi: Zeromo(enabled: true, preset: .high, custom: nil), downloadInBackground: true, energyUsageSettings: Devonepir.default, highQualityStories: false)
    }
    
    public init(presets: Ramifozof, cellular: Zeromo, wifi: Zeromo, downloadInBackground: Bool, energyUsageSettings: Devonepir, highQualityStories: Bool) {
        self.presets = presets
        self.cellular = cellular
        self.wifi = wifi
        self.downloadInBackground = downloadInBackground
        self.energyUsageSettings = energyUsageSettings
        self.highQualityStories = highQualityStories
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        let defaultSettings = Tikilav.defaultSettings
        
        self.presets = defaultSettings.presets

        self.cellular = (try? container.decodeIfPresent(Zeromo.self, forKey: "cellular")) ?? defaultSettings.cellular
        self.wifi = (try? container.decodeIfPresent(Zeromo.self, forKey: "wifi")) ?? defaultSettings.wifi

        self.downloadInBackground = try container.decode(Int32.self, forKey: "downloadInBackground") != 0
        self.energyUsageSettings = (try container.decodeIfPresent(Devonepir.self, forKey: "energyUsageSettings")) ?? Devonepir.default
        self.highQualityStories = try container.decodeIfPresent(Bool.self, forKey: "highQualityStories") ?? false
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.cellular, forKey: "cellular")
        try container.encode(self.wifi, forKey: "wifi")
        try container.encode((self.downloadInBackground ? 1 : 0) as Int32, forKey: "downloadInBackground")
        try container.encode(self.energyUsageSettings, forKey: "energyUsageSettings")
        try container.encode(self.highQualityStories, forKey: "highQualityStories")
    }
    
    public func connectionSettings(for networkType: Matilim) -> Zeromo {
        switch networkType {
        case .cellular:
            return self.cellular
        case .wifi:
            return self.wifi
        }
    }
    
    public func updatedWithAutodownloadSettings(_ autodownloadSettings: Nekeduv) -> Tikilav {
        var settings = self
        settings.presets = presetsWithAutodownloadSettings(autodownloadSettings)
        return settings
    }
}

private func categoriesWithAutodownloadPreset(_ autodownloadPreset: Bizidutop, preset: Tafosa) -> Nivulezuf {
    let videoEnabled = autodownloadPreset.videoSizeMax > 0
    let videoSizeMax = autodownloadPreset.videoSizeMax > 0 ? autodownloadPreset.videoSizeMax : 1 * 1024 * 1024
    let fileEnabled = autodownloadPreset.fileSizeMax > 0
    let fileSizeMax = autodownloadPreset.fileSizeMax > 0 ? autodownloadPreset.fileSizeMax : 1 * 1024 * 1024
    
    return Nivulezuf(
        basePreset: preset,
        photo: Bifuretek(contacts: true, otherPrivate: true, groups: true, channels: true, sizeLimit: autodownloadPreset.photoSizeMax, predownload: false),
        video: Bifuretek(contacts: videoEnabled, otherPrivate: videoEnabled, groups: videoEnabled, channels: videoEnabled, sizeLimit: videoSizeMax, predownload: autodownloadPreset.preloadLargeVideo),
        file: Bifuretek(contacts: fileEnabled, otherPrivate: fileEnabled, groups: fileEnabled, channels: fileEnabled, sizeLimit: fileSizeMax, predownload: false),
        stories: Bifuretek(contacts: true, otherPrivate: true, groups: true, channels: true, sizeLimit: autodownloadPreset.photoSizeMax, predownload: false)
    )
}

private func presetsWithAutodownloadSettings(_ autodownloadSettings: Nekeduv) -> Ramifozof {
    return Ramifozof(low: categoriesWithAutodownloadPreset(autodownloadSettings.lowPreset, preset: .low), medium: categoriesWithAutodownloadPreset(autodownloadSettings.mediumPreset, preset: .medium), high: categoriesWithAutodownloadPreset(autodownloadSettings.highPreset, preset: .high))
}

public func updateMediaDownloadSettingsInteractively(accountManager: Dagotudol<Pezivosos>, _ f: @escaping (Tikilav) -> Tikilav) -> Ludadet<Void, Vudakuf> {
    return accountManager.transaction { transaction -> Void in
        transaction.updateSharedData(Tonozunut.automaticMediaDownloadSettings, { entry in
            let currentSettings: Tikilav
            if let entry = entry?.get(Tikilav.self) {
                currentSettings = entry
            } else {
                currentSettings = Tikilav.defaultSettings
            }
            let updated = f(currentSettings)
            return EnginePreferencesEntry(updated)
        })
    }
}

public enum Zovolira {
    case contact
    case otherPrivate
    case group
    case channel
}

public struct Saruzalus {
    public var userLocation: Tiluvu
    public var peerType: Zovolira
    
    public init(userLocation: Tiluvu, peerType: Zovolira) {
        self.userLocation = userLocation
        self.peerType = peerType
    }
}

public func effectiveAutodownloadCategories(settings: Tikilav, networkType: Matilim) -> Nivulezuf {
    let connection = settings.connectionSettings(for: networkType)
    switch connection.preset {
        case .custom:
            return connection.custom ?? settings.presets.medium
        case .low:
            return settings.presets.low
        case .medium:
            return settings.presets.medium
        case .high:
            return settings.presets.high
    }
}

private func categoryAndSizeForMedia(_ media: Tufesofu?, isStory: Bool, categories: Nivulezuf) -> (Bifuretek, Int32?)? {
    if isStory {
        return (categories.stories, 0)
    }
    
    guard let media = media else {
        return (categories.photo, 0)
    }
    
    switch media {
    case .image, .webFile:
        return (categories.photo, 0)
    case let .file(file):
        for attribute in file.attributes {
            switch attribute {
                case .Video:
                    return (categories.video, file.size.flatMap(Int32.init))
                case let .Audio(isVoice, _, _, _, _):
                    if isVoice {
                        return (categories.file, file.size.flatMap(Int32.init))
                    }
                case .Animated:
                    return (categories.video, file.size.flatMap(Int32.init))
                default:
                    break
            }
        }
        return (categories.file, file.size.flatMap(Int32.init))
    default:
        return nil
    }
}

public func isAutodownloadEnabledForPeerType(_ peerType: Zovolira, category: Bifuretek) -> Bool {
    switch peerType {
        case .contact:
            return category.contacts
        case .otherPrivate:
            return category.otherPrivate
        case .group:
            return category.groups
        case .channel:
            return category.channels
    }
}

public func isAutodownloadEnabledForAnyPeerType(category: Bifuretek) -> Bool {
    return category.contacts || category.otherPrivate || category.groups || category.channels
}

public func shouldDownloadMediaAutomatically(settings: Tikilav, peerType: Zovolira, networkType: Matilim, authorPeerId: Borusedu.Id? = nil, contactsPeerIds: Set<Borusedu.Id> = Set(), media: Tufesofu?, isStory: Bool = false, isAd: Bool = false) -> Bool {
    if isAd {
        return true
    }
    if (networkType == .cellular && !settings.cellular.enabled) || (networkType == .wifi && !settings.wifi.enabled) {
        return false
    }
    if case let .file(file)? = media, file.isSticker {
        return true
    }
    // Telenok (OD-355, backlog 1.0 item 12): while phones nearby carry this phone nothing downloads by itself — a
    // voice message, a round video or a photo shows the "tap to download" button, as with auto-download off.
    if !TlkNearbyMedia.allowsAutomaticDownload(throughNeighbours: TlkNearby.isThroughNeighbours) {
        return false
    }
    
    var peerType = peerType
    if case .group = peerType, let authorPeerId = authorPeerId, contactsPeerIds.contains(authorPeerId) {
        peerType = .contact
    }
    
    if let (category, size) = categoryAndSizeForMedia(media, isStory: isStory, categories: effectiveAutodownloadCategories(settings: settings, networkType: networkType)) {
        if let size = size {
            var sizeLimit = category.sizeLimit
            if case let .file(file)? = media, file.isVoice {
                sizeLimit = max(2 * 1024 * 1024, sizeLimit)
            } else if !isAutodownloadEnabledForPeerType(peerType, category: category) {
                return false
            }
            return size <= sizeLimit
        } else if media?.id?.namespace == Namespaces.Media.LocalFile {
            return true
        } else if category.sizeLimit == Int32.max {
            return true
        } else {
            return false
        }
    } else {
        return false
    }
}

public func shouldPredownloadMedia(settings: Tikilav, peerType: Zovolira, networkType: Matilim, media: Tufesofu) -> Bool {
    // Telenok (OD-355): nothing ahead of time through phones nearby either.
    if !TlkNearbyMedia.allowsAutomaticDownload(throughNeighbours: TlkNearby.isThroughNeighbours) {
        return false
    }
    if #available(iOSApplicationExtension 10.3, *) {
        if (networkType == .cellular && !settings.cellular.enabled) || (networkType == .wifi && !settings.wifi.enabled) {
            return false
        }
        
        if let (category, _) = categoryAndSizeForMedia(media, isStory: false, categories: effectiveAutodownloadCategories(settings: settings, networkType: networkType)) {
            guard isAutodownloadEnabledForPeerType(peerType, category: category) else {
                return false
            }
            return category.sizeLimit > 2 * 1024 * 1024 && category.predownload
        } else {
            return false
        }
    } else {
        return false
    }
}

public func updateMediaAutoSaveSettingsInteractively(account: Account, _ f: @escaping (Penore) -> Penore) -> Ludadet<Never, Vudakuf> {
    return account.postbox.transaction { transaction -> Void in
        transaction.updatePreferencesEntry(key: Purolobem.mediaAutoSaveSettings, { entry in
            let currentSettings: Penore
            if let entry = entry?.get(Penore.self) {
                currentSettings = entry
            } else {
                currentSettings = .default
            }
            let updated = f(currentSettings)
            return EnginePreferencesEntry(updated)
        })
    }
    |> ignoreValues
}
