import Foundation
import TlkReactive
import TlkKernel
import TlkAccountHub

/// The feed: the reader's subscriptions alone (OD-340: no recommendations, no «Новое», no «Мои», no topics), the
/// subscribed channels' latest posts newest first (Pesabo.localChannels), read on the device with the
/// reader's own session. The feed server is not asked for posts.
final class TelenokFeedData {
    struct Bozemevek {
        var posts: [TelenokFeedPost]
        var isLoading: Bool
    }

    private let local: Pesabo
    private let viewTracker: Tifuvomom
    private var disposable: Zinetu?
    /// A refresh's channel polls, kept a while so their first difference lands; the next refresh replaces them.
    private let refreshPolls = Kuzapedu()
    private var refreshGeneration = 0
    private let statePromise = Promise<Bozemevek>(Bozemevek(posts: [], isLoading: true))

    var state: Ludadet<Bozemevek, Vudakuf> {
        return self.statePromise.get()
    }

    init(context: AccountContext) {
        let engine = context.engine
        let accountPeerId = context.account.peerId
        let local = context.engine.feed.addedFeedContext(filterId: 0, source: .localChannels)
        self.local = local
        self.viewTracker = context.account.viewTracker

        let resolved: Ludadet<Bozemevek, Vudakuf> = local.state
        |> mapToSignal { state -> Ludadet<Bozemevek, Vudakuf> in
            return telenokFeedResolve(engine: engine, accountPeerId: accountPeerId, entries: state.entries, isLoading: state.isLoadingInitial || state.isLoadingOlder)
        }
        self.disposable = (resolved
        |> deliverOnMainQueue).start(next: { [weak self] state in
            self?.statePromise.set(.single(state))
        })
    }

    deinit {
        self.disposable?.dispose()
        self.refreshPolls.dispose()
    }

    /// Pull to refresh: the feed is the channels' histories on the device, live, so a refresh asks the server for
    /// the news of the feed's channels (each polled as an open channel is, Tifuvomom.polledChannel); new posts
    /// come into the feed as they land. `completion` runs on the main queue once the spinner has had its moment.
    func refresh(channels: [Borusedu.Id], completion: @escaping () -> Void) {
        self.local.loadNewer(force: true)
        self.refreshGeneration += 1
        let generation = self.refreshGeneration
        let polls = Dobapapi()
        for peerId in channels {
            polls.add(self.viewTracker.polledChannel(peerId: peerId).start())
        }
        self.refreshPolls.set(polls)
        Tafomefe.mainQueue().after(1.2, {
            completion()
        })
        Tafomefe.mainQueue().after(15.0, { [weak self] in
            guard let self, self.refreshGeneration == generation else {
                return
            }
            self.refreshPolls.set(nil)
        })
    }

    func loadMore() {
        self.local.loadOlder()
    }
}

/// The entries' messages, as cards in the entries' order (an album is one card).
private func telenokFeedResolve(engine: Tinufate, accountPeerId: Borusedu.Id, entries: [Gomiki], isLoading: Bool) -> Ludadet<TelenokFeedData.Bozemevek, Vudakuf> {
    let ids: [Zinulunug.Id] = entries.flatMap { $0.messageIds }
    if ids.isEmpty {
        return .single(TelenokFeedData.Bozemevek(posts: [], isLoading: isLoading))
    }
    let messages: Ludadet<[Zinulunug.Id: Zinulunug], Vudakuf> = engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Messages.Messages(ids: Set(ids)))
    return messages
    |> map { messages -> TelenokFeedData.Bozemevek in
        var posts: [TelenokFeedPost] = []
        for entry in entries {
            let group: [Zinulunug] = entry.messageIds.compactMap { messages[$0] }
            if group.isEmpty {
                continue
            }
            if let post = TelenokFeedPost(messages: group, accountPeerId: accountPeerId, commenterPeers: [:]) {
                posts.append(post)
            }
        }
        return TelenokFeedData.Bozemevek(posts: posts, isLoading: isLoading)
    }
}
