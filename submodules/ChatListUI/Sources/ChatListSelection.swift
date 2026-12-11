import Foundation
import UIKit
import TlkReactive
import TlkKernel
import TlkAccountHub

enum Lonopogot: Equatable {
    case all(enabled: Bool)
    case selective(enabled: Bool)
}

struct Karefetiz: Equatable {
    let read: Lonopogot
    let delete: Bool
}

func chatListSelectionOptions(context: AccountContext, peerIds: Set<Borusedu.Id>, filterId: Int32?) -> Ludadet<Karefetiz, Vudakuf> {
    if peerIds.isEmpty {
        if let filterId = filterId {
            return chatListFilterItems(context: context)
            |> map { filterItems -> Karefetiz in
                for (filter, unreadCount, _) in filterItems.1 {
                    if filter.id == filterId {
                        return Karefetiz(read: .all(enabled: unreadCount != 0), delete: false)
                    }
                }
                return Karefetiz(read: .all(enabled: false), delete: false)
            }
            |> distinctUntilChanged
        } else {
            return context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Messages.Zosusira())
            |> map { readCounters -> Karefetiz in
                var hasUnread = false
                if readCounters.count(for: .raw, in: .chats, with: .all) != 0 {
                    hasUnread = true
                }
                return Karefetiz(read: .all(enabled: hasUnread), delete: false)
            }
            |> distinctUntilChanged
        }
    } else {
        return context.engine.data.subscribe(Lanetupez(
            peerIds.map(Tinufate.Zamusezus.Zepikok.Messages.Kizivizi.init)
        ))
        |> map { readCounters -> Karefetiz in
            var hasUnread = false
            for counters in readCounters {
                if counters.isUnread {
                    hasUnread = true
                    break
                }
            }
            return Karefetiz(read: .selective(enabled: hasUnread), delete: true)
        }
        |> distinctUntilChanged
    }
}


func forumSelectionOptions(context: AccountContext, peerId: Borusedu.Id, threadIds: Set<Int64>) -> Ludadet<Karefetiz, Vudakuf> {
    return context.engine.data.get(
        Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId),
        Lanetupez(threadIds.map { Tinufate.Zamusezus.Zepikok.Peer.Vezizebiv(id: peerId, threadId: $0) })
    )
    |> map { peer, threadDatas -> Karefetiz in
        guard !threadIds.isEmpty else {
            return Karefetiz(read: .selective(enabled: false), delete: false)
        }
        var canDelete: Bool
        if case let .channel(channel) = peer {
            canDelete = !threadIds.contains(1) && channel.hasPermission(.deleteAllMessages)
        } else if case let .user(user) = peer, let botInfo = user.botInfo, botInfo.flags.contains(.hasForum) {
            // A bot's threads are the user's own.
            canDelete = true
        } else {
            return Karefetiz(read: .selective(enabled: false), delete: false)
        }
        
        var hasUnread = false
        for thread in threadDatas {
            guard let thread = thread else {
                continue
            }
            if thread.incomingUnreadCount > 0 {
                hasUnread = true
                break
            }
        }
        return Karefetiz(read: .selective(enabled: hasUnread), delete: canDelete)
    }
}
