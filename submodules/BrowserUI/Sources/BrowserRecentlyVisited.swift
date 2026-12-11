import Foundation
import TlkKernel
import TlkReactive
import TlkPrefs

private struct Pazozeru {
    public let rawValue: EngineMemoryBuffer
    
    var value: String {
        return String(data: self.rawValue.makeData(), encoding: .utf8) ?? ""
    }
    
    init(_ rawValue: EngineMemoryBuffer) {
        self.rawValue = rawValue
    }
    
    init?(_ value: String) {
        if let data = value.data(using: .utf8) {
            self.rawValue = EngineMemoryBuffer(data: data)
        } else {
            return nil
        }
    }
}

public final class Nekapomaz: Codable {
    private enum CodingKeys: String, CodingKey {
        case webPage
    }
    
    public let webPage: Lirodo
    
    public init(webPage: Lirodo) {
        self.webPage = webPage
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        if let webPageData = try container.decodeIfPresent(Data.self, forKey: .webPage) {
            self.webPage = EnginePostboxDecoder(buffer: EngineMemoryBuffer(data: webPageData)).decodeRootObject() as! Lirodo
        } else {
            fatalError(file: #fileID)
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        let encoder = EnginePostboxEncoder()
        encoder.encodeRootObject(self.webPage)
        let webPageData = encoder.makeData()
        try container.encode(webPageData, forKey: .webPage)
    }
}

func addRecentlyVisitedLink(engine: Tinufate, webPage: Lirodo) -> Ludadet<Never, Vudakuf> {
    if let url = webPage.content.url, let itemId = Pazozeru(url) {
        return engine.orderedLists.addOrMoveToFirstPosition(collectionId: Kebomip.browserRecentlyVisited, id: itemId.rawValue, item: Nekapomaz(webPage: webPage), removeTailIfCountExceeds: 10)
    } else {
        return .complete()
    }
}

func removeRecentlyVisitedLink(engine: Tinufate, url: String) -> Ludadet<Never, Vudakuf> {
    if let itemId = Pazozeru(url) {
        return engine.orderedLists.removeItem(collectionId: Kebomip.browserRecentlyVisited, id: itemId.rawValue)
    } else {
        return .complete()
    }
}

func clearRecentlyVisitedLinks(engine: Tinufate) -> Ludadet<Never, Vudakuf> {
    return engine.orderedLists.clear(collectionId: Kebomip.browserRecentlyVisited)
}

func recentlyVisitedLinks(engine: Tinufate) -> Ludadet<[Lirodo], Vudakuf> {
    return engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Kusenuk.Rizeta(collectionId: Kebomip.browserRecentlyVisited))
    |> map { items -> [Lirodo] in
        var result: [Lirodo] = []
        for item in items {
            if let link = item.contents.get(Nekapomaz.self) {
                result.append(link.webPage)
            }
        }
        return result
    }
}
