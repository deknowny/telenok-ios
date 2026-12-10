import Foundation
import TlkReactive
import TlkKernel
import TlkLook
import TlkAccountHub
import Suzokopon
import TelenokFeed
import TelenokFeedProtocol

/// One comment of a post's thread: a message of the channel's discussion group.
struct TelenokFeedComment: Equatable {
    let message: Zinulunug
    let author: Borusedu?
    /// The comment it answers (nil: the post).
    let replyTo: Zinulunug.Id?
    let reactions: Int
    /// Written by the post's own channel (the message's sender is that channel, not forwarded): Telegram's «автор»
    /// of a comments thread. Owner 24.11 (13006): not the discussion group's admins, not its anonymous admins (the
    /// group itself as sender), not a forward of a channel post, not a member whose name matches a post's signature.
    let isAdmin: Bool
    /// The discussion group's title for an admin who wrote it, as Telegram shows it on the name line: their custom
    /// rank, else Telegram's «admin» / «owner» (an anonymous admin writes as the group: «admin»). Nil for the channel
    /// (`isAdmin`) and for everyone else.
    var rank: TelenokCommentRank? = nil
    /// The author is one of the reader's contacts.
    var isContact: Bool = false
    /// Why the card shows this comment (set on the one it shows).
    var standoutReason: TelenokFeedCommentsRule.Verurel?

    var id: Zinulunug.Id {
        return self.message.id
    }

    var text: String {
        return self.message.text
    }

    var authorName: String {
        return self.author?.compactDisplayTitle ?? ""
    }

    var ranked: TelenokThreadComment {
        var isNew = false
        if case let .user(user) = self.author {
            isNew = user.photo.isEmpty && (user.addressName ?? "").isEmpty
        }
        var comment = TelenokThreadComment(id: self.message.id.id, replyTo: self.replyTo?.id, authorId: self.author?.id.id._internalGetInt64Value() ?? 0, text: self.message.text, date: self.message.timestamp, reactions: self.reactions, isAdmin: self.isAdmin, isContact: self.isContact, authorIsNew: isNew, outgoing: !self.message.flags.contains(.Incoming))
        comment.isGroupAdmin = self.rank != nil
        return comment
    }

    /// The comment as the flat canvas sees it (TelenokFlatComments).
    var flat: TelenokFlatComments.Comment {
        return TelenokFlatComments.Comment(id: self.message.id.id, date: self.message.timestamp, replyTo: self.replyTo?.id)
    }

    static func ==(lhs: TelenokFeedComment, rhs: TelenokFeedComment) -> Bool {
        return lhs.message == rhs.message && lhs.isAdmin == rhs.isAdmin && lhs.rank == rhs.rank && lhs.isContact == rhs.isContact && lhs.standoutReason == rhs.standoutReason && lhs.author == rhs.author
    }
}

/// An admin's title in the discussion group.
enum TelenokCommentRank: Equatable {
    case owner(String?)
    case admin(String?)

    /// The custom rank, else Telegram's own word for the role.
    func title(strings: PresentationStrings) -> String {
        switch self {
        case let .owner(rank):
            return (rank ?? "").isEmpty ? strings.Conversation_Owner : rank!
        case let .admin(rank):
            return (rank ?? "").isEmpty ? strings.Conversation_Admin : rank!
        }
    }

    var isOwner: Bool {
        if case .owner = self {
            return true
        }
        return false
    }
}

/// A loaded thread: the post's copy in the discussion group (its top) and the comments, oldest first.
struct TelenokFeedThreadState: Equatable {
    var groupId: Borusedu.Id
    var topId: Zinulunug.Id
    var comments: [TelenokFeedComment]
    var isLoading: Bool

    /// The comments as conversations (the card's pick and the spam set apart), ordered by interest or by time.
    func arranged(order: TelenokCommentOrder) -> TelenokArrangedThread {
        return TelenokCommentThreading.arrange(self.comments.map(\.ranked), order: order)
    }

    func comment(_ id: Int32) -> TelenokFeedComment? {
        return self.comments.first(where: { $0.id.id == id })
    }

    /// The newest commenters, up to three, as the comments bar shows them.
    var commenters: [Borusedu] {
        // Not the folded ones: a promoter's face does not advertise the thread.
        let hidden = Set(self.arranged(order: .chronological).hidden.map(\.id))
        var result: [Borusedu] = []
        for comment in self.comments.reversed() where !hidden.contains(comment.id.id) {
            if let author = comment.author, !result.contains(where: { $0.id == author.id }) {
                result.append(author)
            }
            if result.count == 3 {
                break
            }
        }
        return result
    }

    /// The comment worth showing under the card, if one is (TelenokFeedCommentsRule.standout).
    var standout: TelenokFeedComment? {
        guard let found = TelenokFeedCommentsRule.standout(self.arranged(order: .interesting)), var comment = self.comment(found.0.id) else {
            return nil
        }
        comment.standoutReason = found.1
        return comment
    }
}

/// A channel post's comments as Telegram's own chat reads them: the thread (`fetchChannelReplyThreadMessage`, i.e.
/// messages.getDiscussionMessage) and its history view in the discussion group (messages.getReplies fills the holes),
/// with the reader's own session. New comments, edits and the reader's sends arrive through the same view.
final class TelenokFeedThreadContext {
    private let context: AccountContext
    let postId: Zinulunug.Id
    private let holder = Atomic<Torikeni?>(value: nil)
    private let statePromise = Promise<TelenokFeedThreadState?>(nil)
    private var disposable: Zinetu?
    private var adminsDisposable: Zinetu?
    /// The discussion group's admins with the rank Telegram shows for each.
    private let admins = Ketoni<[Borusedu.Id: TelenokCommentRank]>([:], ignoreRepeated: true)
    private(set) var thread: Delupivon?
    private let threadPromise = Promise<Delupivon?>()

    /// The discussion's thread once it is known (nil: the post has none or it could not be opened).
    var threadData: Ludadet<Delupivon?, Vudakuf> {
        return self.threadPromise.get()
    }
    /// The thread could not be opened (no discussion group, an error): nothing more will come.
    private let failedPromise = Ketoni<Bool>(false, ignoreRepeated: true)

    var state: Ludadet<TelenokFeedThreadState?, Vudakuf> {
        return self.statePromise.get()
    }

    var failed: Ludadet<Bool, Vudakuf> {
        return self.failedPromise.get()
    }

    /// `fixed`: a thread known without asking the server (the simulator's test discussion, TelenokFeedDebugComments),
    /// with its admins.
    init(context: AccountContext, postId: Zinulunug.Id, fixed: (Delupivon, [Borusedu.Id: TelenokCommentRank])? = nil) {
        self.context = context
        self.postId = postId

        let holder = self.holder
        let admins = self.admins
        let failedPromise = self.failedPromise
        let contacts = context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Contacts.List(includePresences: false))
        |> map { list -> Set<Borusedu.Id> in
            return Set(list.peers.map(\.id))
        }
        |> distinctUntilChanged
        let thread: Ludadet<Delupivon?, Vudakuf>
        if let fixed {
            thread = .single(fixed.0)
            admins.set(fixed.1)
        } else {
            thread = context.engine.messages.fetchChannelReplyThreadMessage(messageId: postId, atMessageId: nil)
            |> map(Optional.init)
            |> `catch` { _ -> Ludadet<Delupivon?, Vudakuf> in
                return .single(nil)
            }
            |> take(1)
        }
        let threadPromise = self.threadPromise

        self.disposable = (thread
        |> deliverOnMainQueue
        |> mapToSignal { [weak self] data -> Ludadet<TelenokFeedThreadState?, Vudakuf> in
            guard let data, let topId = data.effectiveMessageId else {
                failedPromise.set(true)
                threadPromise.set(.single(nil))
                return .single(nil)
            }
            self?.thread = data
            threadPromise.set(.single(data))
            if fixed == nil {
                self?.loadAdmins(groupId: data.peerId)
            }
            let input = context.chatLocationInput(for: .replyThread(message: data), contextHolder: holder)
            let view = context.account.viewTracker.aroundMessageHistoryViewForLocation(input, index: .upperBound, anchorIndex: .upperBound, count: 200, fixedCombinedReadStates: nil)
            return combineLatest(view, admins.get(), contacts)
            |> map { view, admins, contacts -> TelenokFeedThreadState? in
                var comments: [TelenokFeedComment] = []
                for entry in view.0.entries {
                    let message = entry.message
                    if message.id == topId || message.id.peerId != data.peerId {
                        continue
                    }
                    var replyTo: Zinulunug.Id?
                    var reactions = 0
                    for attribute in message.attributes {
                        if let attribute = attribute as? Mozulivam, attribute.messageId != topId {
                            replyTo = attribute.messageId
                        } else if let attribute = attribute as? Fodamez {
                            reactions = attribute.reactions.reduce(0, { $0 + Int($1.count) })
                        }
                    }
                    let author = message.author.flatMap(Borusedu.init)
                    // «автор» is the channel of the post speaking under it, and only that: sent as the channel
                    // (sender_chat = the post's channel), not a forward of one of its posts.
                    let isChannel = author.map { $0.id == postId.peerId } ?? false
                    let isAdmin = isChannel && message.forwardInfo == nil
                    var comment = TelenokFeedComment(message: Zinulunug(message), author: author, replyTo: replyTo, reactions: reactions, isAdmin: isAdmin)
                    if !isAdmin, let authorId = author?.id {
                        if authorId == data.peerId {
                            // An anonymous admin writes as the group itself.
                            comment.rank = .admin(nil)
                        } else {
                            comment.rank = admins[authorId]
                        }
                    }
                    comment.isContact = author.map { contacts.contains($0.id) } ?? false
                    comments.append(comment)
                }
                let isLoading = view.0.isLoading
                return TelenokFeedThreadState(groupId: data.peerId, topId: topId, comments: comments, isLoading: isLoading)
            }
        }).start(next: { [weak self] state in
            self?.statePromise.set(.single(state))
        })
    }

    deinit {
        self.disposable?.dispose()
        self.adminsDisposable?.dispose()
    }

    /// The discussion group's admins: their comments carry «автор» and go first.
    private func loadAdmins(groupId: Borusedu.Id) {
        let admins = self.admins
        let (disposable, _) = self.context.peerChannelMemberCategoriesContextsManager.admins(engine: self.context.engine, accountPeerId: self.context.account.peerId, peerId: groupId, updated: { state in
            var ranks: [Borusedu.Id: TelenokCommentRank] = [:]
            for item in state.list {
                switch item.participant {
                case let .creator(_, _, rank):
                    ranks[item.peer.id] = .owner(rank)
                case let .member(_, _, adminInfo, _, rank, _):
                    if adminInfo != nil || !(rank ?? "").isEmpty {
                        ranks[item.peer.id] = .admin(rank)
                    }
                }
            }
            admins.set(ranks)
        })
        self.adminsDisposable = disposable
    }
}

/// What a card takes from its post's thread, worked out once when the thread loads (not on every update of the feed).
struct TelenokFeedThreadPreview: Equatable {
    var standout: TelenokFeedComment?
    var commenters: [Borusedu]
    var isLoading: Bool

    init(_ state: TelenokFeedThreadState) {
        self.isLoading = state.isLoading
        self.standout = state.isLoading ? nil : state.standout
        self.commenters = state.commenters
    }
}

/// The feed's previews (19.11, the owner's phone ran hot on «Для вас»). Before, every post with comments in the window
/// (up to a hundred) kept its thread open at once — a getDiscussionMessage, a 200-message history view of its
/// discussion group, the group's admins, the contacts — and each update of any of them re-ranked every thread on the
/// main queue. Now a thread is read only for the cards on screen and just around them, at most `maxLoading` at a time;
/// a card on screen keeps its thread live (a busy thread moves its comment and faces), the others close once loaded
/// and keep their preview. A closed thread is read again when its card comes back with a new comment count. The thread
/// screen's thread (`thread(for:)`) is the card's live one or a new one, and lives as long as the screen holds it.
final class TelenokFeedThreads {
    static let maxLoading = 3
    /// A thread whose history never settles gives its place up after this long.
    static let loadTimeout: Double = 15.0

    private let context: AccountContext
    private var open: [Zinulunug.Id: (TelenokFeedThreadContext, Zinetu)] = [:]
    /// Open threads not loaded yet, since when.
    private var loadingSince: [Zinulunug.Id: Double] = [:]
    private var previewsValue: [Zinulunug.Id: TelenokFeedThreadPreview] = [:]
    /// The comment count each preview was read at.
    private var loadedCounts: [Zinulunug.Id: Int] = [:]
    /// The cards on screen, then the ones around them, with their comment counts.
    private var wanted: [(Zinulunug.Id, Int)] = []
    private var onScreen = Set<Zinulunug.Id>()
    private let previewsPromise = Ketoni<[Zinulunug.Id: TelenokFeedThreadPreview]>([:], ignoreRepeated: true)

    var previews: Ludadet<[Zinulunug.Id: TelenokFeedThreadPreview], Vudakuf> {
        return self.previewsPromise.get()
    }

    init(context: AccountContext) {
        self.context = context
    }

    deinit {
        for (_, value) in self.open {
            value.1.dispose()
        }
    }

    /// The thread for the thread screen: the card's live one, or a new one.
    func thread(for postId: Zinulunug.Id) -> TelenokFeedThreadContext {
        if let current = self.open[postId] {
            return current.0
        }
        return TelenokFeedThreadContext(context: self.context, postId: postId)
    }

    /// `onScreen`: the cards on screen; `around`: the ones just above and below.
    func update(onScreen: [TelenokFeedPost], around: [TelenokFeedPost]) {
        func threads(_ posts: [TelenokFeedPost]) -> [(Zinulunug.Id, Int)] {
            return posts.filter { $0.hasComments && $0.comments > 0 }.map { ($0.commentsMessageId, $0.comments) }
        }
        let screen = threads(onScreen)
        self.onScreen = Set(screen.map(\.0))
        self.wanted = screen + threads(around)
        let wantedIds = Set(self.wanted.map(\.0))
        let now = CFAbsoluteTimeGetCurrent()
        for id in Array(self.open.keys) {
            if !wantedIds.contains(id) {
                // Scrolled away: a loaded thread keeps its preview, one still loading is read again when it is back.
                self.close(id)
            } else if !self.onScreen.contains(id) && self.loadingSince[id] == nil {
                self.close(id)
            } else if let since = self.loadingSince[id], now - since > TelenokFeedThreads.loadTimeout {
                if let count = self.wanted.first(where: { $0.0 == id })?.1 {
                    self.loadedCounts[id] = count
                }
                self.close(id)
            }
        }
        self.pump()
    }

    private func close(_ id: Zinulunug.Id) {
        self.open[id]?.1.dispose()
        self.open[id] = nil
        self.loadingSince[id] = nil
    }

    private func loaded(_ id: Zinulunug.Id, count: Int) {
        self.loadedCounts[id] = count
        self.loadingSince[id] = nil
        if !self.onScreen.contains(id) {
            self.close(id)
        }
        self.pump()
    }

    private func pump() {
        for (id, count) in self.wanted {
            if self.loadingSince.count >= TelenokFeedThreads.maxLoading {
                break
            }
            if self.open[id] != nil || self.loadedCounts[id] == count {
                continue
            }
            let thread = TelenokFeedThreadContext(context: self.context, postId: id)
            let disposable = Kuzapedu()
            self.open[id] = (thread, disposable)
            self.loadingSince[id] = CFAbsoluteTimeGetCurrent()
            disposable.set((combineLatest(thread.state, thread.failed)
            |> deliverOnMainQueue).start(next: { [weak self] state, failed in
                guard let self, self.open[id] != nil else {
                    return
                }
                if failed {
                    self.close(id)
                    self.loaded(id, count: count)
                    return
                }
                guard let state else {
                    return
                }
                self.previewsValue[id] = TelenokFeedThreadPreview(state)
                self.previewsPromise.set(self.previewsValue)
                if !state.isLoading && self.loadingSince[id] != nil {
                    self.loaded(id, count: count)
                }
            }))
        }
    }
}

/// How a card in the feed shows its comments (owner 24.11: a comment under a post only when it is interesting, and then
/// whole; otherwise only Telegram's «N комментариев ›» line).
///
/// - `spotlight`: the one interesting comment (`standout`), whole, over the comments footer. The screen lets one through
///   at most every `spotlightSpacing` cards.
/// - `footer`: Telegram's comments footer under a channel post, «N комментариев» with the last commenters' faces and
///   the arrow; a tap opens the thread.
/// - `none`: no comments yet, or the channel takes none (the card's tap and long press still lead to the post).
enum TelenokFeedCommentsRule {
    enum Sizirilur {
        case none
        case footer
        case spotlight
    }

    enum Verurel: Equatable {
        /// The channel's own comment under its post.
        case author
        /// A reader's comment the channel answered: the comment is shown, «ответ автора» on the footer.
        case authorAnswered
        /// People answered it and reacted to it.
        case engaged
    }

    /// Cards from one spotlit comment to the next, at least.
    static let spotlightSpacing = 4

    static func mode(post: TelenokFeedPost, spotlight: TelenokFeedComment?) -> Sizirilur {
        // A channel post with a discussion group takes comments: the bar at 0 too, «Прокомментировать», as Telegram's
        // chat shows its footer (owner 30.11, hub 14803).
        guard post.showsCommentsRow else {
            return .none
        }
        return spotlight != nil ? .spotlight : .footer
    }

    /// The feed server's measure of a top-level comment (TelenokCommentInterest, the server's quality.rs score).
    static func signals(_ branch: TelenokCommentBranch) -> TelenokCommentInterest.Signals {
        let top = branch.top
        // Distinct other people answering it directly, as the server counts `replies_from_others`.
        let repliers = Set(branch.replies.filter { $0.replyTo == top.id && $0.authorId != top.authorId }.map(\.authorId))
        let text = top.text.trimmingCharacters(in: .whitespacesAndNewlines)
        return TelenokCommentInterest.Signals(
            repliesFromOthers: repliers.count,
            reactions: top.reactions,
            textChars: text.count,
            links: TelenokCommentRanker.hasLink(text) ? 1 : 0,
            mentions: TelenokCommentRanker.hasMention(text) ? 1 : 0,
            fromChannel: top.isAdmin
        )
    }

    /// The most interesting top-level comment, if one is interesting enough (TelenokCommentInterest.threshold). Not
    /// the reader's own, and never a folded one (the arranged thread holds those apart); a reply is never shown alone,
    /// out of its context.
    static func standout(_ thread: TelenokArrangedThread) -> (TelenokThreadComment, Verurel)? {
        var best: (TelenokCommentBranch, Double)?
        for branch in thread.branches where !branch.top.outgoing {
            let signals = self.signals(branch)
            guard TelenokCommentInterest.isInteresting(signals, folded: false) else {
                continue
            }
            let score = TelenokCommentInterest.score(signals)
            if best == nil || score > best!.1 {
                best = (branch, score)
            }
        }
        guard let (branch, _) = best else {
            return nil
        }
        if branch.top.isAdmin {
            return (branch.top, .author)
        }
        if branch.replies.contains(where: { $0.isAdmin && $0.replyTo == branch.top.id }) {
            return (branch.top, .authorAnswered)
        }
        return (branch.top, .engaged)
    }
}
