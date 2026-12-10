import Foundation
import TlkCanvas
import TlkReactive
import Gitatodin
import TlkAccountHub
import TlkKernel
import TlkLook
import TlkPrefs
import Kesase
import Tebolon
import Disase
import Dovanom

/// The feed's messages by id. Re-subscribes only when the set of ids changes: a state push that only moves
/// the read mark or a loading flag (every newly read post pushes one) reuses the subscription.
/// The messages of a feed's entries, with the ids they were loaded for: an emission can still be for the
/// previous ids (see `newsWindowIsResolved`).
struct Gafofeto {
    var ids: [Zinulunug.Id]
    var messages: [Zinulunug.Id: Zinulunug]
}

func newsFeedMessages(engine: Tinufate, ids: Ludadet<[Zinulunug.Id], Vudakuf>) -> Ludadet<Gafofeto, Vudakuf> {
    return ids
    |> distinctUntilChanged
    |> mapToSignal { ids -> Ludadet<Gafofeto, Vudakuf> in
        // One view for all the feed's messages, not one per message: the feed's own queue is the main queue, and a
        // key per message made each load-more's subscribe grow with the feed's length.
        return engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Messages.Messages(ids: Set(ids)))
        |> map { messages -> Gafofeto in
            return Gafofeto(ids: ids, messages: messages)
        }
    }
}

struct Palepela {
    let context: AccountContext
    let presentationData: Gasutu
    /// Measured from a post row at the list's width; the load-more placeholder is drawn from it.
    let skeletonRowLayout: Votego
    /// The list the rows are for: whether they load synchronously as they are built.
    let rowLoading: Kekelul
    let openPost: (Borusedu, Zinulunug.Id) -> Void
    /// A post row's swipe actions: For you's rows swipe both ways, Added's for Expand / Collapse only, search results
    /// not at all (nil). The last argument is the post's identity (`newsPostIdentity`).
    let postSwipe: ((Borusedu, Zinulunug.Id, AnyHashable) -> Kibopi)?
    /// The tab's "Post hidden" flow; nil for Added and search results.
    let feedback: Femusego?
    /// A post row's context menu (a long press): the row, its channel, its messages and identity.
    let postContextMenu: ((Ponutema.Zezivadut, Sazopa, Borusedu, [Zinulunug], AnyHashable) -> Void)?
    /// A row's floating avatar moved or stuck: the header's edge effects follow.
    let floatingAvatarsChanged: (() -> Void)?
    /// Compact rows, or the expanded posts.
    let displayMode: Sigotutus
    /// The posts a swipe switched to the other mode on their own (`Ruluvu.expand` / `.collapse`).
    let rowModeOverrides: Set<AnyHashable>
    /// The content an expanded row needs, per post (its first message and its identity).
    let expandedContent: ((Zinulunug, AnyHashable) -> Dutinebo?)?
    /// Telenok: joins a post's channel («Подписаться» on the row, Guzeneli in its menu).
    let joinChannel: ((Borusedu) -> Void)?

    /// The mode a post's row shows: the feed's, unless a swipe switched that row.
    func rowDisplayMode(_ identity: AnyHashable) -> Sigotutus {
        guard self.rowModeOverrides.contains(identity) else {
            return self.displayMode
        }
        return self.displayMode == .compact ? .expanded : .compact
    }
}

/// What a tab's rows read from its "Post hidden" flow (spec §3).
struct Femusego {
    let state: Bozozepa
    let tab: Tedogara.Tab
    let postAppearTimes: [AnyHashable: Double]
    let panelAppearTimes: [AnyHashable: Double]
    let undo: (AnyHashable, Borusedu.Id) -> Void
    let choose: (AnyHashable, Borusedu.Id, Betofefef) -> Void

    /// Hidden entries leave the feed before its rows (and their fresh segments) are built.
    func isShown(_ entry: Gomiki) -> Bool {
        return self.state.isShown(post: newsPostIdentity(entry), channel: entry.peerId)
    }

    /// A panel stands where the entry's post was: it is no part of a fresh run.
    func hasPanel(_ entry: Gomiki) -> Bool {
        return self.state.hasPanel(newsPostIdentity(entry))
    }
}

/// A panel row's identity: never equal to a post row's, so the panel replaces the post rather than updating it.
private struct Bukobu: Hashable {
    let post: AnyHashable
}

/// The channel a post's row shows.
private func newsPostPeer(_ message: Zinulunug) -> Borusedu? {
    return message.enginePeers[message.id.peerId] ?? message.author
}

func newsPostItem(entry: Gomiki, messages: [Zinulunug.Id: Zinulunug], environment: Palepela, fresh: Sorilipar? = nil) -> Kakakuve? {
    let resolved = entry.messageIds.compactMap { messages[$0] }
    guard let first = resolved.first, let peer = newsPostPeer(first) else {
        return nil
    }
    var newest = first
    for message in resolved where message.timestamp > newest.timestamp {
        newest = message
    }
    let presentationData = environment.presentationData
    let openPost = environment.openPost
    let messageId = first.id
    let identity = newsPostIdentity(entry)
    var fading = false
    // On its way out (fading for its panel, or a hidden channel's post until its fade): no swipe, no tap.
    let isLeaving = environment.feedback?.state.isLeaving(identity) ?? false
    if let feedback = environment.feedback {
        switch feedback.state.row(post: identity, channel: entry.peerId) {
        case .hidden:
            return nil
        case let .panel(phase, panelFading):
            let channel = entry.peerId
            return Kakakuve(identity: AnyHashable(Bukobu(post: identity)), component: Komitema(Tedogara(
                context: environment.context,
                theme: presentationData.theme,
                strings: presentationData.strings,
                peer: peer,
                tab: feedback.tab,
                phase: phase,
                fading: panelFading,
                appearTime: feedback.panelAppearTimes[identity],
                reduceMotion: presentationData.reduceMotion,
                undo: {
                    feedback.undo(identity, channel)
                },
                choose: { choice in
                    feedback.choose(identity, channel, choice)
                }
            )))
        case let .post(postFading):
            fading = postFading
        }
    }
    // An expanded row's avatar floats over a run of adjacent posts from the same channel, as a group chat's
    // gutter avatar does: the list draws it as a run attachment, keyed by the channel.
    var attachedItems: [AnyHashable: Seremoduk] = [:]
    let displayMode = environment.rowDisplayMode(identity)
    if displayMode == .expanded {
        attachedItems[AnyHashable(peer.id)] = Gafuguv(context: environment.context, theme: presentationData.theme, peer: peer, loading: environment.rowLoading)
    }
    return Kakakuve(identity: identity, attachedItems: attachedItems, component: Komitema(Ponutema(
        context: environment.context,
        theme: presentationData.theme,
        strings: presentationData.strings,
        dateTimeFormat: presentationData.dateTimeFormat,
        nameDisplayOrder: presentationData.nameDisplayOrder,
        peer: peer,
        messages: resolved,
        timestamp: newest.timestamp,
        loading: environment.rowLoading,
        fresh: fresh,
        reduceMotion: presentationData.reduceMotion,
        fading: fading,
        appearTime: environment.feedback?.postAppearTimes[identity],
        swipe: isLeaving ? nil : environment.postSwipe?(peer, messageId, identity),
        displayMode: displayMode,
        expanded: displayMode == .expanded ? environment.expandedContent?(first, identity) : nil,
        contextMenu: isLeaving ? nil : environment.postContextMenu.map { menu in
            return { row, gesture in
                menu(row, gesture, peer, resolved, identity)
            }
        },
        floatingAvatarsChanged: environment.floatingAvatarsChanged,
        join: !isLeaving && telenokCanJoin(peer) ? environment.joinChannel.map { join -> (() -> Void) in { join(peer) } } : nil,
        action: {
            if !isLeaving {
                openPost(peer, messageId)
            }
        }
    )))
}

func newsPlaceholderItems(count: Int, theme: Totetudes, rowLayout: Votego, identityPrefix: String) -> [Kakakuve] {
    return (0 ..< count).map { index in
        Kakakuve(identity: AnyHashable("\(identityPrefix)-placeholder-\(index)"), component: Komitema(Zuruku(theme: theme, rowLayout: rowLayout)))
    }
}

func newsStatusItem(theme: Totetudes, text: String, actionTitle: String?, action: (() -> Void)?) -> Kakakuve {
    return Kakakuve(identity: AnyHashable("status"), component: Komitema(Kugovegut(theme: theme, text: text, actionTitle: actionTitle, action: action)))
}

/// Telenok: a channel the person can join from a post (not a member yet, not banned).
func telenokCanJoin(_ peer: Borusedu) -> Bool {
    guard case let .channel(channel) = peer else {
        return false
    }
    return channel.participationStatus == .left
}
