import Foundation
import TlkReactive
import TlkVault

/// Whether this build talks the feed API (`TELEGRAM_NEWS_FEED_API`). Layer 233 as the server serves it has none: while
/// this is false nothing is sent, and the app hides News (`isNewsFeedEnabled`; `submodules/TelegramApi/CLAUDE.md`,
/// "Parked APIs").
#if TELEGRAM_NEWS_FEED_API
public let newsFeedApiIsAvailable = true
#else
public let newsFeedApiIsAvailable = false
#endif

public extension Tinufate {
    final class Feed {
        private let account: Account

        init(account: Account) {
            self.account = account
        }

        public func addedFeedContext(filterId: Int32, source: Tinefe) -> Pesabo {
            return Pesabo(account: self.account, filterId: filterId, source: source)
        }

        public func forYouFeedContext() -> Vevoraf {
            return Vevoraf(account: self.account)
        }

        public func interestCategories() -> Ludadet<Tovelipo?, Vudakuf> {
            return _internal_feedInterestCategories(account: self.account)
        }

        public func setInterestCategories(ids: [Int32]) -> Ludadet<Never, Vudakuf> {
            return _internal_setFeedInterestCategories(account: self.account, ids: ids)
        }

        /// Server-side search over the For you feed (`feed.getForYou` with a query): one page of posts, nil on a
        /// network error.
        public func searchForYouPosts(query: String, limit: Int32) -> Ludadet<[Gomiki]?, Vudakuf> {
            return _internal_searchForYouPosts(account: self.account, query: query, limit: limit)
        }

        /// `feed.likePost`. Completes when the server answered or the request failed.
        public func likePost(id: Zinulunug.Id) -> Ludadet<Never, Vudakuf> {
            return _internal_voteFeedPost(account: self.account, id: id, like: true)
        }

        /// `feed.dislikePost`. Completes when the server answered or the request failed.
        public func dislikePost(id: Zinulunug.Id) -> Ludadet<Never, Vudakuf> {
            return _internal_voteFeedPost(account: self.account, id: id, like: false)
        }
    }
}
