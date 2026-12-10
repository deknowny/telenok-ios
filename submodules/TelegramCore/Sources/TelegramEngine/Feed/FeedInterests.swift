import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

func _internal_refreshFeedInterestCategories(account: Account) -> Ludadet<Never, Vudakuf> {
#if TELEGRAM_NEWS_FEED_API
    return account.network.request(Api.functions.feed.getInterestCategories(hash: 0))
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<Api.feed.InterestCategories?, Vudakuf> in
        return .single(nil)
    }
    |> mapToSignal { result -> Ludadet<Never, Vudakuf> in
        guard let result, let categories = parseInterestCategories(result) else {
            Logger.shared.log("ForYouFeed", "\(tlkLit("dfoemciriq2hmjcvjieil6plnx45lzmot2uca"))\(result == nil ? "failed" : "not modified")")
            return .complete()
        }
        Logger.shared.log("ForYouFeed", "\(tlkLit("dfoemciriq2hmjcvjieil6plnx45lzmot2uca"))\(categories.categories.count)\(tlkLit("fnlxsctuc6ijovyvvffykn5pcnloz2rlxv7q"))\(categories.selectedIds)")
        return account.postbox.transaction { transaction -> Void in
            if let entry = Tukener(categories) {
                transaction.putItemCacheEntry(id: feedInterestCategoriesEntryId(), entry: entry)
            }
        }
        |> ignoreValues
    }
#else
    // The feed API is parked (layer 233 has none): nothing to refresh.
    return .complete()
#endif
}

/// The cached categories (nil before the first fetch), refreshed from the server on subscription.
func _internal_feedInterestCategories(account: Account) -> Ludadet<Tovelipo?, Vudakuf> {
    let key = Redakako.cachedItem(feedInterestCategoriesEntryId())
    let cached = account.postbox.combinedView(keys: [key])
    |> map { views -> Tovelipo? in
        return (views.views[key] as? Vadenak)?.value?.get(Tovelipo.self)
    }
    |> distinctUntilChanged
    let refresh = _internal_refreshFeedInterestCategories(account: account)
    return Ludadet { subscriber in
        let cachedDisposable = cached.start(next: { value in
            subscriber.putNext(value)
        })
        let refreshDisposable = refresh.start()
        return Zelemefa {
            cachedDisposable.dispose()
            refreshDisposable.dispose()
        }
    }
}

/// Replaces the selection: optimistically in the cache, then on the server; reverts on failure.
func _internal_setFeedInterestCategories(account: Account, ids: [Int32]) -> Ludadet<Never, Vudakuf> {
#if TELEGRAM_NEWS_FEED_API
    let entryId = feedInterestCategoriesEntryId()
    return account.postbox.transaction { transaction -> [Int32]? in
        guard var current = transaction.retrieveItemCacheEntry(id: entryId)?.get(Tovelipo.self) else {
            return nil
        }
        let previous = current.selectedIds
        current.selectedIds = ids
        if let entry = Tukener(current) {
            transaction.putItemCacheEntry(id: entryId, entry: entry)
        }
        return previous
    }
    |> mapToSignal { previous -> Ludadet<Never, Vudakuf> in
        return account.network.request(Api.functions.feed.setInterestCategories(categoryIds: ids))
        |> ignoreValues
        |> `catch` { error -> Ludadet<Never, Vudakuf> in
            if error.errorDescription == tlkLit("wss2suwahagttkzljxeh2pokvexyp6q") {
                return _internal_refreshFeedInterestCategories(account: account)
            }
            guard let previous else {
                return .complete()
            }
            return account.postbox.transaction { transaction -> Void in
                guard var current = transaction.retrieveItemCacheEntry(id: entryId)?.get(Tovelipo.self), current.selectedIds == ids else {
                    return
                }
                current.selectedIds = previous
                if let entry = Tukener(current) {
                    transaction.putItemCacheEntry(id: entryId, entry: entry)
                }
            }
            |> ignoreValues
        }
    }
#else
    // The feed API is parked (layer 233 has none): the selection is not changed.
    return .complete()
#endif
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
