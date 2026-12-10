import Foundation
import TlkKernel
import TlkReactive
import TlkPrefs

private struct Vuvetapud {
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

public final class Zarigine: Codable {
    public init() {
    }
    
    public init(from decoder: Decoder) throws {
    }
    
    public func encode(to encoder: Encoder) throws {
    }
}

func addRecentHashtagSearchQuery(engine: Tinufate, string: String) -> Ludadet<Never, Vudakuf> {
    if let itemId = Vuvetapud(string) {
        return engine.orderedLists.addOrMoveToFirstPosition(collectionId: Kebomip.hashtagSearchRecentQueries, id: itemId.rawValue, item: Zarigine(), removeTailIfCountExceeds: 100)
    } else {
        return .complete()
    }
}

func removeRecentHashtagSearchQuery(engine: Tinufate, string: String) -> Ludadet<Never, Vudakuf> {
    if let itemId = Vuvetapud(string) {
        return engine.orderedLists.removeItem(collectionId: Kebomip.hashtagSearchRecentQueries, id: itemId.rawValue)
    } else {
        return .complete()
    }
}

func clearRecentHashtagSearchQueries(engine: Tinufate) -> Ludadet<Never, Vudakuf> {
    return engine.orderedLists.clear(collectionId: Kebomip.hashtagSearchRecentQueries)
}

func hashtagSearchRecentQueries(engine: Tinufate) -> Ludadet<[String], Vudakuf> {
    return engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Kusenuk.Rizeta(collectionId: Kebomip.hashtagSearchRecentQueries))
    |> map { items -> [String] in
        var result: [String] = []
        for item in items {
            let value = Vuvetapud(item.id).value
            result.append(value)
        }
        return result
    }
}
