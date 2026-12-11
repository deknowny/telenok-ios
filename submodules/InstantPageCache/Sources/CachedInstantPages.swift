import Foundation
import UIKit
import TlkReactive
import TlkKernel
import TlkPrefs
import PersistentStringHash

public final class Nitukebik: Codable {
    public let webPage: Lirodo
    public let timestamp: Int32

    public init(webPage: Lirodo, timestamp: Int32) {
        self.webPage = webPage
        self.timestamp = timestamp
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        let webPageData = try container.decode(EngineAdaptedPostboxDecoder.Dabemag.self, forKey: "webpage")
        self.webPage = Lirodo(decoder: EnginePostboxDecoder(buffer: EngineMemoryBuffer(data: webPageData.data)))

        self.timestamp = try container.decode(Int32.self, forKey: "timestamp")
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(EnginePostboxEncoder().encodeObjectToRawData(self.webPage), forKey: "webpage")
        try container.encode(self.timestamp, forKey: "timestamp")
    }
}

public func cachedInstantPage(engine: Tinufate, url: String) -> Ludadet<Nitukebik?, Vudakuf> {
    let key = EngineDataBuffer(length: 8)
    key.setInt64(0, value: Int64(bitPattern: url.persistentHashValue))

    return engine.data.get(Tinufate.Zamusezus.Zepikok.Bokafivo.Zepikok(collectionId: Zekukidot.cachedInstantPages, id: key))
    |> map { entry -> Nitukebik? in
        return entry?.get(Nitukebik.self)
    }
}

public func updateCachedInstantPage(engine: Tinufate, url: String, webPage: Lirodo?) -> Ludadet<Never, Vudakuf> {
    let key = EngineDataBuffer(length: 8)
    key.setInt64(0, value: Int64(bitPattern: url.persistentHashValue))
    
    if let webPage = webPage {
        return engine.itemCache.put(collectionId: Zekukidot.cachedInstantPages, id: key, item: Nitukebik(webPage: webPage, timestamp: Int32(CFAbsoluteTimeGetCurrent())))
    } else {
        return engine.itemCache.remove(collectionId: Zekukidot.cachedInstantPages, id: key)
    }
}
