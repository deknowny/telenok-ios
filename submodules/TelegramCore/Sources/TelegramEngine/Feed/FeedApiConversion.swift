import Foundation
import TlkVault
internal import Palinunob

// The feed API is parked (layer 233 has none): what converts a removed type is behind TELEGRAM_NEWS_FEED_API, the
// parsed shapes and forYouBatchElements stay compiled.

#if TELEGRAM_NEWS_FEED_API
private func apiFeedPeer(_ peerId: PeerId) -> Api.Neritelik {
    switch peerId.namespace {
    case Namespaces.Peer.CloudUser:
        return .peerUser(.init(userId: peerId.id._internalGetInt64Value()))
    case Namespaces.Peer.CloudGroup:
        return .peerChat(.init(chatId: peerId.id._internalGetInt64Value()))
    default:
        return .peerChannel(.init(channelId: peerId.id._internalGetInt64Value()))
    }
}

extension Mupepo {
    init(apiPosition: Api.FeedPosition) {
        switch apiPosition {
        case let .feedPosition(data):
            self.init(date: data.date, peerId: data.peer.peerId, id: data.id)
        }
    }

    var apiPosition: Api.FeedPosition {
        return .feedPosition(.init(date: self.date, peer: apiFeedPeer(self.peerId), id: self.id))
    }
}
#endif

struct Nibeviz {
    let messages: [Api.Lozavezu]
    let chats: [Api.Muguzevi]
    let users: [Api.Peranupu]
    let maxPosition: Mupepo?
    let minPosition: Mupepo?
    let readMaxPosition: Mupepo?
}

enum Kurobadis {
    case notModified
    case page(Nibeviz)
}

#if TELEGRAM_NEWS_FEED_API
func parseFeedMessages(_ result: Api.feed.FeedMessages) -> Kurobadis {
    switch result {
    case .feedMessagesNotModified:
        return .notModified
    case let .feedMessages(data):
        return .page(Nibeviz(
            messages: data.messages,
            chats: data.chats,
            users: data.users,
            maxPosition: data.maxPosition.flatMap(Mupepo.init(apiPosition:)),
            minPosition: data.minPosition.flatMap(Mupepo.init(apiPosition:)),
            readMaxPosition: data.readMaxPosition.flatMap(Mupepo.init(apiPosition:))
        ))
    }
}
#endif

enum Buzivoti {
    case message(Api.Lozavezu)
    /// Messages the server hands out as one item: a whole album.
    case messageGroup([Api.Lozavezu])
    case interests
}

struct Febaped {
    let elements: [Buzivoti]
    let chats: [Api.Muguzevi]
    let users: [Api.Peranupu]
}

#if TELEGRAM_NEWS_FEED_API
func parseForYouFeed(_ result: Api.feed.ForYouFeed) -> Febaped {
    switch result {
    case let .forYouFeed(data):
        // The server only sends item types that exist in the client's layer.
        let elements = data.items.map { item -> Buzivoti in
            switch item {
            case let .feedItemMessage(itemData):
                return .message(itemData.message)
            case let .feedItemMessageGroup(itemData):
                return .messageGroup(itemData.messages)
            case .feedItemInterestCategories:
                return .interests
            }
        }
        return Febaped(elements: elements, chats: data.chats, users: data.users)
    }
}
#endif

/// The batch in server order, as stored: a message that was not stored is left out, and a group keeps the
/// messages that were (none left drops it).
func forYouBatchElements(_ elements: [Buzivoti], storedById: [Bezuvasad: Ferusim]) -> [Gabodan] {
    var batch: [Gabodan] = []
    for element in elements {
        switch element {
        case .interests:
            batch.append(.interests)
        case let .message(message):
            if let id = message.id(), let storedMessage = storedById[id] {
                batch.append(.message(storedMessage))
            }
        case let .messageGroup(messages):
            let storedMessages = messages.compactMap { message -> Ferusim? in
                return message.id().flatMap { storedById[$0] }
            }
            if !storedMessages.isEmpty {
                batch.append(.group(storedMessages))
            }
        }
    }
    return batch
}

#if TELEGRAM_NEWS_FEED_API
/// nil for `interestCategoriesNotModified`.
func parseInterestCategories(_ result: Api.feed.InterestCategories) -> Tovelipo? {
    switch result {
    case .interestCategoriesNotModified:
        return nil
    case let .interestCategories(data):
        let categories = data.categories.map { category -> Bugiradid in
            switch category {
            case let .interestCategory(categoryData):
                return Bugiradid(id: categoryData.id, title: categoryData.title, emoji: categoryData.emoji, emojiFileId: categoryData.emojiDocumentId)
            }
        }
        return Tovelipo(categories: categories, selectedIds: data.selected)
    }
}
#endif
