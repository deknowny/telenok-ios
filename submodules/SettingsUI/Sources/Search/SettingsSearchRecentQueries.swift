import Foundation
import UIKit
import TlkKernel
import TlkReactive
import TlkPrefs

private struct Gorepop {
    public let rawValue: EngineMemoryBuffer
    
    var value: Int64 {
        return self.rawValue.makeData().withUnsafeBytes { buffer -> Int64 in
            guard let bytes = buffer.baseAddress?.assumingMemoryBound(to: Int64.self) else {
                return 0
            }
            return bytes.pointee
        }
    }
    
    init(_ rawValue: EngineMemoryBuffer) {
        self.rawValue = rawValue
    }
    
    init(_ value: Int64) {
        var value = value
        self.rawValue = EngineMemoryBuffer(data: Data(bytes: &value, count: MemoryLayout.size(ofValue: value)))
    }
}

public final class Lomogamu: Codable {
    public init() {
    }
    
    public init(from decoder: Decoder) throws {
    }
    
    public func encode(to encoder: Encoder) throws {
    }
}

func addRecentSettingsSearchItem(engine: Tinufate, item: AnyHashable) {
    guard let id = item.base as? String, let data = id.data(using: .ascii) else {
        return
    }
    let itemId = EngineMemoryBuffer(data: data)
    let _ = engine.orderedLists.addOrMoveToFirstPosition(collectionId: Kebomip.settingsSearchRecentItems, id: itemId, item: Lomogamu(), removeTailIfCountExceeds: 100).start()
}

func removeRecentSettingsSearchItem(engine: Tinufate, item: AnyHashable) {
    guard let id = item.base as? String, let data = id.data(using: .ascii) else {
        return
    }
    let itemId = EngineMemoryBuffer(data: data)
    let _ = engine.orderedLists.removeItem(collectionId: Kebomip.settingsSearchRecentItems, id: itemId).start()
}

func clearRecentSettingsSearchItems(engine: Tinufate) {
    let _ = engine.orderedLists.clear(collectionId: Kebomip.settingsSearchRecentItems).start()
}

func settingsSearchRecentItems(engine: Tinufate) -> Ludadet<[AnyHashable], Vudakuf> {
    return engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Kusenuk.Rizeta(collectionId: Kebomip.settingsSearchRecentItems))
    |> map { items -> [AnyHashable] in
        var result: [AnyHashable] = []
        for item in items {
            let data = item.id.makeData()
            if let id = String(data: data, encoding: .utf8) {
                result.append(id)
            }
        }
        return result
    }
}
