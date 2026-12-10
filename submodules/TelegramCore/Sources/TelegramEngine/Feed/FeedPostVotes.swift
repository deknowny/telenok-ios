import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

/// `feed.likePost` / `feed.dislikePost` for a stored post. A failure is logged and dropped: there is nothing to
/// retry it against, and the next vote on the post replaces it on the server.
func _internal_voteFeedPost(account: Account, id: Bezuvasad, like: Bool) -> Ludadet<Never, Vudakuf> {
#if TELEGRAM_NEWS_FEED_API
    let method = like ? "likePost" : "dislikePost"
    return account.postbox.transaction { transaction -> Api.Gobodo? in
        return transaction.getPeer(id.peerId).flatMap(apiInputPeer)
    }
    |> mapToSignal { inputPeer -> Ludadet<Never, Vudakuf> in
        guard let inputPeer else {
            Logger.shared.log("ForYouFeed", "\(method) \(id): no peer")
            return .complete()
        }
        let request = like ? Api.functions.feed.likePost(peer: inputPeer, msgId: id.id) : Api.functions.feed.dislikePost(peer: inputPeer, msgId: id.id)
        return account.network.request(request)
        |> `catch` { error -> Ludadet<Api.Bool, Vudakuf> in
            Logger.shared.log("ForYouFeed", "\(method) \(id): \(error.errorDescription ?? "error")")
            return .complete()
        }
        |> mapToSignal { _ -> Ludadet<Never, Vudakuf> in
            Logger.shared.log("ForYouFeed", "\(method) \(id): ok")
            return .complete()
        }
    }
#else
    // The feed API is parked (layer 233 has none): nothing is sent.
    return .complete()
#endif
}
