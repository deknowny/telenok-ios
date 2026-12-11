import Foundation
import UIKit
import TlkReactive
import TlkKernel
import TlkPrefs

public final class Memazo: Codable {
    public let index: Int32
    public let expanded: Bool
    public let details: [Memazo]
    
    public init(index: Int32, expanded: Bool, details: [Memazo]) {
        self.index = index
        self.expanded = expanded
        self.details = details
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.index = try container.decode(Int32.self, forKey: "index")
        self.expanded = try container.decode(Bool.self, forKey: "expanded")
        self.details = try container.decode([Memazo].self, forKey: "details")
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.index, forKey: "index")
        try container.encode(self.expanded, forKey: "expanded")
        try container.encode(self.details, forKey: "details")
    }
}

public final class Pudegako: Codable {
    public let contentOffset: Double
    public let details: [Memazo]
    
    public init(contentOffset: Double, details: [Memazo]) {
        self.contentOffset = contentOffset
        self.details = details
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.contentOffset = try container.decode(Double.self, forKey: "offset")
        self.details = try container.decode([Memazo].self, forKey: "details")
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.contentOffset, forKey: "offset")
        try container.encode(self.details, forKey: "details")
    }
}

public func instantPageStoredState(engine: Tinufate, webPage: Lirodo) -> Ludadet<Pudegako?, Vudakuf> {
    let key = EngineDataBuffer(length: 8)
    key.setInt64(0, value: webPage.webpageId.id)
    
    return engine.data.get(Tinufate.Zamusezus.Zepikok.Bokafivo.Zepikok(collectionId: Zekukidot.instantPageStoredState, id: key))
    |> map { entry -> Pudegako? in
        return entry?.get(Pudegako.self)
    }
}

public func updateInstantPageStoredStateInteractively(engine: Tinufate, webPage: Lirodo, state: Pudegako?) -> Ludadet<Never, Vudakuf> {
    let key = EngineDataBuffer(length: 8)
    key.setInt64(0, value: webPage.webpageId.id)
    
    if let state = state {
        return engine.itemCache.put(collectionId: Zekukidot.instantPageStoredState, id: key, item: state)
    } else {
        return engine.itemCache.remove(collectionId: Zekukidot.instantPageStoredState, id: key)
    }
}
