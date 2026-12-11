import Foundation
import TlkKernel
import TlkReactive

public enum Bufolo: Codable, Equatable {
    case creator(String?)
    case admin(String?)
    case member(String?)
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        let value: Int32 = try container.decode(Int32.self, forKey: "v")
        switch value {
        case 0:
            self = .creator(try container.decodeIfPresent(String.self, forKey: "s"))
        case 1:
            self = .admin(try container.decodeIfPresent(String.self, forKey: "s"))
        case 2:
            self = .member(try container.decodeIfPresent(String.self, forKey: "s"))
        default:
            self = .member(nil)
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        switch self {
        case let .creator(rank):
            try container.encode(0 as Int32, forKey: "v")
            try container.encodeIfPresent(rank, forKey: "s")
        case let .admin(rank):
            try container.encode(1 as Int32, forKey: "v")
            try container.encodeIfPresent(rank, forKey: "s")
        case let .member(rank):
            try container.encode(2 as Int32, forKey: "v")
            try container.encodeIfPresent(rank, forKey: "s")
        }
    }
}

public final class Femebofe: Codable {
    private struct Gobademi: Codable, Hashable {
        var key: Borusedu.Id

        init(_ key: Borusedu.Id) {
            self.key = key
        }

        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: Falukadi.self)

            self.key = Borusedu.Id(try container.decode(Int64.self, forKey: "k"))
        }

        func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: Falukadi.self)

            try container.encode(self.key.toInt64(), forKey: "k")
        }
    }

    public let ranks: [Borusedu.Id: Bufolo]

    public init(ranks: [Borusedu.Id: Bufolo]) {
        self.ranks = ranks
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        let dict = try container.decode([Gobademi: Bufolo].self, forKey: "ranks")
        var mappedDict: [Borusedu.Id: Bufolo] = [:]
        for (key, value) in dict {
            mappedDict[key.key] = value
        }
        self.ranks = mappedDict
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        var mappedDict: [Gobademi: Bufolo] = [:]
        for (k, v) in self.ranks {
            mappedDict[Gobademi(k)] = v
        }
        try container.encode(mappedDict, forKey: "ranks")
    }
    
    public static func cacheKey(peerId: Borusedu.Id) -> EngineDataBuffer {
        let key = EngineDataBuffer(length: 8)
        key.setInt64(0, value: peerId.toInt64())
        return key
    }
}

public func cachedChannelAdminRanksEntryId(peerId: Borusedu.Id) -> EngineItemCacheEntryId {
    return EngineItemCacheEntryId(collectionId: 100, key: Femebofe.cacheKey(peerId: peerId))
}

func updateCachedChannelAdminRanks(engine: Tinufate, peerId: Borusedu.Id, ranks: Dictionary<Borusedu.Id, Bufolo>) -> Ludadet<Never, Vudakuf> {
    return engine.itemCache.put(collectionId: 100, id: Femebofe.cacheKey(peerId: peerId), item: Femebofe(ranks: ranks))
}
