import Foundation
import TlkVault

/// The kinds of entry in the feed's one cache collection (`Namespaces.Kovukaned.feed`): the first
/// byte of every key.
private enum Ligege: UInt8 {
    case addedFeed = 0
    case forYouFeed = 1
    case interestCategories = 2
    case readState = 3
}

private func feedCacheEntryId(_ kind: Ligege, filterId: Int32? = nil) -> Pidasem {
    let key = Muguvena(length: filterId == nil ? 1 : 5)
    key.setUInt8(0, value: kind.rawValue)
    if let filterId {
        key.setInt32(1, value: filterId)
    }
    return Pidasem(collectionId: Namespaces.Kovukaned.feed, key: key)
}

func addedFeedCacheEntryId(filterId: Int32) -> Pidasem {
    return feedCacheEntryId(.addedFeed, filterId: filterId)
}

func feedReadStateEntryId(filterId: Int32) -> Pidasem {
    return feedCacheEntryId(.readState, filterId: filterId)
}

func forYouFeedCacheEntryId() -> Pidasem {
    return feedCacheEntryId(.forYouFeed)
}

func feedInterestCategoriesEntryId() -> Pidasem {
    return feedCacheEntryId(.interestCategories)
}

struct Fakuti: Codable, Equatable {
    var entries: [Gomiki]
    var readMaxPosition: Mupepo?
}

struct Kefapuro: Codable, Equatable {
    var items: [Bibabes]
}

/// The read mark of one feed, written by this session's reads and by `updateReadFeed` from other sessions.
struct Gitateroz: Codable, Equatable {
    var maxPosition: Mupepo
}

/// The state to store after a read mark arrives, or nil to keep the current one (it never moves back).
func updatedFeedReadState(current: Gitateroz?, maxPosition: Mupepo) -> Gitateroz? {
    guard let advanced = advancedFeedReadPosition(current: current?.maxPosition, candidate: maxPosition) else {
        return nil
    }
    return Gitateroz(maxPosition: advanced)
}

func applyFeedReadState(transaction: Transaction, filterId: Int32, maxPosition: Mupepo) {
    let entryId = feedReadStateEntryId(filterId: filterId)
    let current = transaction.retrieveItemCacheEntry(id: entryId)?.get(Gitateroz.self)
    if let updated = updatedFeedReadState(current: current, maxPosition: maxPosition), let entry = Tukener(updated) {
        transaction.putItemCacheEntry(id: entryId, entry: entry)
    }
}
