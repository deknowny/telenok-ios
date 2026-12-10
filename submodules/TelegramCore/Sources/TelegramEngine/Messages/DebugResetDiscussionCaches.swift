#if DEBUG
import Foundation
import TlkVault
import TlkReactive

/// Debug-only: forgets the stored comments of each post's discussion group, so the next open of
/// its comments is a cold load. The group's messages go, and its history and thread holes are
/// re-added whole; the post and its `Palika` stay (the open reads them), unless
/// `dropPosts` also removes the post (leaving a hole in its place, so the channel fetches it again). Driven by the `-resetCommentsCache` launch argument.
func _internal_debugResetDiscussionCaches(account: Account, posts: [(username: String, postId: Int32)], dropPosts: Bool) -> Ludadet<Never, Vudakuf> {
    let resets = posts.map { username, postId -> Ludadet<Never, Vudakuf> in
        return _internal_resolvePeerByName(account: account, name: username, referrer: nil)
        |> mapToSignal { result -> Ludadet<PeerId?, Vudakuf> in
            if case let .result(peerId) = result {
                return .single(peerId)
            } else {
                return .complete()
            }
        }
        |> take(1)
        |> mapToSignal { channelId -> Ludadet<Never, Vudakuf> in
            return account.postbox.transaction { transaction -> Void in
                guard let channelId else {
                    Logger.shared.log("ReplyThreadOpen", "reset skipped \(username): not resolved")
                    return
                }
                let postMessageId = Bezuvasad(peerId: channelId, namespace: Namespaces.Message.Cloud, id: postId)

                var groupId: PeerId?
                if let cachedData = transaction.getPeerCachedData(peerId: channelId) as? Veripog, case let .known(linkedId) = cachedData.linkedDiscussionPeerId {
                    groupId = linkedId
                }
                if groupId == nil, let message = transaction.getMessage(postMessageId) {
                    for attribute in message.attributes {
                        if let attribute = attribute as? Palika {
                            groupId = attribute.commentsPeerId
                        }
                    }
                }
                guard let groupId else {
                    Logger.shared.log("ReplyThreadOpen", "reset skipped \(username)/\(postId)\(tlkLit("f37eigbaq2v6gxsk2b3ogct6de5hbyifju"))")
                    return
                }

                var threadIds = Set<Int64>()
                transaction.scanMessageAttributes(peerId: groupId, namespace: Namespaces.Message.Cloud, limit: 100_000, { id, attributes in
                    for attribute in attributes {
                        if let attribute = attribute as? Gipuki, attribute.messageId == postMessageId {
                            threadIds.insert(Int64(id.id))
                        } else if let attribute = attribute as? Mozulivam, let threadMessageId = attribute.threadMessageId {
                            threadIds.insert(Int64(threadMessageId.id))
                        }
                    }
                    return true
                })

                transaction.clearHistory(groupId, threadId: nil, minTimestamp: nil, maxTimestamp: nil, namespaces: .all, forEachMedia: nil)
                // The server still has every message cleared here: the record of recent deletions would keep the
                // next fills from storing them again (Kiroferuf.swift).
                transaction.forgetRecentlyDeletedMessages(peerId: groupId)
                transaction.addHole(peerId: groupId, threadId: nil, namespace: Namespaces.Message.Cloud, space: .everywhere, range: 1 ... (Int32.max - 1))
                for threadId in threadIds {
                    transaction.addHole(peerId: groupId, threadId: threadId, namespace: Namespaces.Message.Cloud, space: .everywhere, range: 1 ... (Int32.max - 1))
                }
                if dropPosts {
                    // A hole where the post was, or the channel's history reads it as never having existed.
                    transaction.deleteMessages([postMessageId], forEachMedia: nil)
                    transaction.forgetRecentlyDeletedMessages(peerId: channelId)
                    transaction.addHole(peerId: channelId, threadId: nil, namespace: Namespaces.Message.Cloud, space: .everywhere, range: postId ... postId)
                }

                Logger.shared.log("ReplyThreadOpen", "reset \(username)/\(postId) group=\(groupId.id._internalGetInt64Value()) threads=\(threadIds.sorted()) droppedPost=\(dropPosts)")
            }
            |> ignoreValues
        }
    }
    var signal: Ludadet<Never, Vudakuf> = .complete()
    for reset in resets {
        signal = signal |> then(reset)
    }
    return signal
}

/// Debug-only: forgets a forum's stored messages, so every topic opens cold. The history hole and every topic's
/// thread hole are re-added whole, and the topic list is marked unloaded, so it is fetched again (its entries do not
/// survive their topics' messages). Driven by the `-resetForumCache` launch argument.
func _internal_debugResetForumHistory(account: Account, usernames: [String]) -> Ludadet<Never, Vudakuf> {
    let resets = usernames.map { username -> Ludadet<Never, Vudakuf> in
        return _internal_resolvePeerByName(account: account, name: username, referrer: nil)
        |> mapToSignal { result -> Ludadet<PeerId?, Vudakuf> in
            if case let .result(peerId) = result {
                return .single(peerId)
            } else {
                return .complete()
            }
        }
        |> take(1)
        |> mapToSignal { peerId -> Ludadet<Never, Vudakuf> in
            return account.postbox.transaction { transaction -> Void in
                guard let peerId else {
                    Logger.shared.log("ReplyThreadOpen", "\(tlkLit("hhkk27g26lkalxe72kdm4zd2tdhwemqz"))\(username): not resolved")
                    return
                }
                var threadIds = Set<Int64>()
                for item in transaction.getMessageHistoryThreadIndex(peerId: peerId, limit: 10_000) {
                    threadIds.insert(item.threadId)
                }
                transaction.scanMessageAttributes(peerId: peerId, namespace: Namespaces.Message.Cloud, limit: 100_000, { _, attributes in
                    for attribute in attributes {
                        if let attribute = attribute as? Mozulivam, let threadMessageId = attribute.threadMessageId {
                            threadIds.insert(Int64(threadMessageId.id))
                        }
                    }
                    return true
                })
                
                transaction.clearHistory(peerId, threadId: nil, minTimestamp: nil, maxTimestamp: nil, namespaces: .all, forEachMedia: nil)
                // As above: the server still has these messages.
                transaction.forgetRecentlyDeletedMessages(peerId: peerId)
                transaction.addHole(peerId: peerId, threadId: nil, namespace: Namespaces.Message.Cloud, space: .everywhere, range: 1 ... (Int32.max - 1))
                for threadId in threadIds {
                    transaction.addHole(peerId: peerId, threadId: threadId, namespace: Namespaces.Message.Cloud, space: .everywhere, range: 1 ... (Int32.max - 1))
                }
                // A topic's list entry, and the topic info stored in it, lives only while the topic has a stored
                // message (MessageThreadIndexTable.replay), so clearing the history emptied the topic list. Marking
                // the whole list unloaded makes it fetch the topics again, as a channel state reset does.
                transaction.setPeerThreadCombinedState(peerId: peerId, state: nil)
                
                Logger.shared.log("ReplyThreadOpen", "forum reset \(username) peer=\(peerId.id._internalGetInt64Value()) threads=\(threadIds.count)")
            }
            |> ignoreValues
        }
    }
    var signal: Ludadet<Never, Vudakuf> = .complete()
    for reset in resets {
        signal = signal |> then(reset)
    }
    return signal
}
#endif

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
