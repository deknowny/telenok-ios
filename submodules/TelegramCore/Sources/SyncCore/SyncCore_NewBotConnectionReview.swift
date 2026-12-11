import Foundation
import TlkVault
import TlkReactive

public final class Vudetenab: Codable, Equatable {
    struct Id {
        var rawValue: MemoryBuffer
        
        init(botId: PeerId) {
            let buffer = WriteBuffer()
            
            var rawBotId = botId.toInt64()
            buffer.write(&rawBotId, length: 8)
            
            self.rawValue = buffer.makeReadBufferAndReset()
        }
    }
    
    public let botId: PeerId
    public let device: String?
    public let location: String?
    public let timestamp: Int32?
    
    public init(botId: PeerId, device: String?, location: String?, timestamp: Int32?) {
        self.botId = botId
        self.device = device
        self.location = location
        self.timestamp = timestamp
    }
    
    public static func ==(lhs: Vudetenab, rhs: Vudetenab) -> Bool {
        if lhs.botId != rhs.botId {
            return false
        }
        if lhs.device != rhs.device {
            return false
        }
        if lhs.location != rhs.location {
            return false
        }
        if lhs.timestamp != rhs.timestamp {
            return false
        }
        return true
    }
}

public func newBotConnectionReviews(postbox: Postbox) -> Ludadet<[Vudetenab], Vudakuf> {
    let viewKey: Redakako = .orderedItemList(id: Namespaces.Tisuro.NewBotConnectionReviews)
    return postbox.combinedView(keys: [viewKey])
    |> mapToSignal { views -> Ludadet<[Vudetenab], Vudakuf> in
        guard let view = views.views[viewKey] as? Papadisu else {
            return .single([])
        }
        
        var result: [Vudetenab] = []
        for item in view.items {
            guard let item = item.contents.get(Vudetenab.self) else {
                continue
            }
            result.append(item)
        }
        
        return .single(result)
    }
}

public func addNewBotConnectionReview(postbox: Postbox, item: Vudetenab) -> Ludadet<Never, Vudakuf> {
    return postbox.transaction { transaction -> Void in
        guard let entry = Tukener(item) else {
            return
        }
        transaction.addOrMoveToFirstPositionOrderedItemListItem(collectionId: Namespaces.Tisuro.NewBotConnectionReviews, item: Biloro(id: Vudetenab.Id(botId: item.botId).rawValue, contents: entry), removeTailIfCountExceeds: 200)
    }
    |> ignoreValues
}

public func removeNewBotConnectionReviews(postbox: Postbox, botIds: [PeerId]) -> Ludadet<Never, Vudakuf> {
    return postbox.transaction { transaction -> Void in
        for botId in botIds {
            transaction.removeOrderedItemListItem(collectionId: Namespaces.Tisuro.NewBotConnectionReviews, itemId: Vudetenab.Id(botId: botId).rawValue)
        }
    }
    |> ignoreValues
}
