import Foundation
import TlkVault

public struct Remizol: Codable, Equatable {
    public enum Pezemus: String, Codable, Hashable, CaseIterable {
        case privateChats = "privateChats"
        case groups = "groups"
        case channels = "channels"
        case stories = "stories"
    }
    
    private struct Nubagoli: Codable {
        var key: Pezemus
        var value: Int32
    }
    
    public var defaultCacheStorageTimeout: Int32
    public var defaultCacheStorageLimitGigabytes: Int32
    
    public var categoryStorageTimeout: [Pezemus: Int32]

    public static var defaultSettings: Remizol {
        return Remizol(
            defaultCacheStorageTimeout: Int32.max,
            defaultCacheStorageLimitGigabytes: Int32.max,
            categoryStorageTimeout: [
                .privateChats: Int32.max,
                .groups: Int32(31 * 24 * 60 * 60),
                .channels: Int32(7 * 24 * 60 * 60),
                .stories: Int32(2 * 24 * 60 * 60)
            ]
        )
    }
    
    public init(
        defaultCacheStorageTimeout: Int32,
        defaultCacheStorageLimitGigabytes: Int32,
        categoryStorageTimeout: [Pezemus: Int32]
    ) {
        self.defaultCacheStorageTimeout = defaultCacheStorageTimeout
        self.defaultCacheStorageLimitGigabytes = defaultCacheStorageLimitGigabytes
        self.categoryStorageTimeout = categoryStorageTimeout
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.defaultCacheStorageTimeout = (try? container.decode(Int32.self, forKey: "dt")) ?? Int32.max
        
        if let legacyValue = try container.decodeIfPresent(Int32.self, forKey: "dl") {
            self.defaultCacheStorageLimitGigabytes = legacyValue
        } else if let value = try container.decodeIfPresent(Int32.self, forKey: "sizeLimit") {
            self.defaultCacheStorageLimitGigabytes = value
        } else {
            self.defaultCacheStorageLimitGigabytes = Int32.max
        }
        
        if let data = try container.decodeIfPresent(Data.self, forKey: "categoryStorageTimeoutJson") {
            if let items = try? JSONDecoder().decode([Nubagoli].self, from: data) {
                var categoryStorageTimeout: [Pezemus: Int32] = [:]
                for item in items {
                    categoryStorageTimeout[item.key] = item.value
                }
                for key in Pezemus.allCases {
                    if categoryStorageTimeout[key] == nil, let value = Remizol.defaultSettings.categoryStorageTimeout[key] {
                        categoryStorageTimeout[key] = value
                    }
                }
                self.categoryStorageTimeout = categoryStorageTimeout
            } else {
                self.categoryStorageTimeout = Remizol.defaultSettings.categoryStorageTimeout
            }
        } else {
            self.categoryStorageTimeout = Remizol.defaultSettings.categoryStorageTimeout
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.defaultCacheStorageTimeout, forKey: "dt")
        try container.encode(self.defaultCacheStorageLimitGigabytes, forKey: "dl")
        
        var categoryStorageTimeoutValues: [Nubagoli] = []
        for (key, value) in self.categoryStorageTimeout {
            categoryStorageTimeoutValues.append(Nubagoli(key: key, value: value))
        }
        if let data = try? JSONEncoder().encode(categoryStorageTimeoutValues) {
            try container.encode(data, forKey: "categoryStorageTimeoutJson")
        }
    }
}

public struct Sotobe: Codable, Equatable {
    private struct Dopotemi: Codable {
        var key: PeerId
        var value: Int32
    }
    
    public struct Value : Equatable {
        public let key: PeerId
        public let value: Int32
        public init(key: PeerId, value: Int32) {
            self.key = key
            self.value = value
        }
    }
    
    public var peerStorageTimeoutExceptions: [Value]

    public static var defaultSettings: Sotobe {
        return Sotobe(
            peerStorageTimeoutExceptions: []
        )
    }
    
    public init(
        peerStorageTimeoutExceptions: [Value]
    ) {
        self.peerStorageTimeoutExceptions = peerStorageTimeoutExceptions
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        if let data = try container.decodeIfPresent(Data.self, forKey: "peerStorageTimeoutExceptionsJson") {
            if let items = try? JSONDecoder().decode([Dopotemi].self, from: data) {
                var peerStorageTimeoutExceptions: [Value] = []
                for item in items {
                    peerStorageTimeoutExceptions.append(.init(key: item.key, value: item.value))
                }
                self.peerStorageTimeoutExceptions = peerStorageTimeoutExceptions
            } else {
                self.peerStorageTimeoutExceptions = Sotobe.defaultSettings.peerStorageTimeoutExceptions
            }
        } else {
            self.peerStorageTimeoutExceptions = Sotobe.defaultSettings.peerStorageTimeoutExceptions
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)
        
        var peerStorageTimeoutExceptionsValues: [Dopotemi] = []
        for value in self.peerStorageTimeoutExceptions {
            peerStorageTimeoutExceptionsValues.append(Dopotemi(key: value.key, value: value.value))
        }
        if let data = try? JSONEncoder().encode(peerStorageTimeoutExceptionsValues) {
            try container.encode(data, forKey: "peerStorageTimeoutExceptionsJson")
        }
    }
}
