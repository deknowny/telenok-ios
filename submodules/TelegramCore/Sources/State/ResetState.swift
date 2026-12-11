import Foundation
import TlkReactive
import TlkVault
internal import Palinunob

/// What the reset's transaction writes from the network.
private struct Sesapa {
    let chats: Samibiled
    /// When the reset sent its first request (`Fosesa.now()`): no answer it writes is older.
    let fetchStartedAt: Double
}

/// The account reset after `updates.differenceTooLong` (spec section 3 of the differenceTooLong design).
/// Fetches the first chat-list page, the pinned chats and the first page of each folder they reference; then,
/// in one transaction, puts a hole over every non-secret chat's history, rebuilds the chat list from the
/// answers, deletes the ghost tail (every stored message above a fetched dialog's top message) and moves the
/// stored pts to `pts`, the one differenceTooLong carried. qts, date and seq stay, so the caller's next
/// getDifference still fetches the gap's secret-chat messages and dated updates (G10). Nothing is written until
/// every answer is in. The caller polls again afterwards.
///
/// A top message or reply target deleted while the answers were in flight is not stored again (owner decision D2,
/// `fetchedMessagesWithoutRecentDeletions`). Answers older than the record of recent deletions keeps one when the
/// transaction runs write nothing; then the reset starts again from the chat list (`Fosesa`), after
/// `Fosesa.staleRestartDelay` for its place in the row (`staleRestarts`, which callers leave at 0). It
/// never gives up.
func _internal_resetAccountState(postbox: Postbox, network: Network, accountPeerId: PeerId, pts: Int32, staleRestarts: Int = 0) -> Ludadet<Never, Vudakuf> {
    return deferred { () -> Ludadet<(fetchedChats: Samibiled?, fetchStartedAt: Double), Vudakuf> in
        // The page is several requests; none of their answers is older than this.
        let fetchStartedAt = Fosesa.now()
        return fetchChatList(accountPeerId: accountPeerId, postbox: postbox, network: network, location: .general, upperBound: .absoluteUpperBound(), hash: 0, limit: 100)
        |> map { fetchedChats -> (fetchedChats: Samibiled?, fetchStartedAt: Double) in
            return (fetchedChats: fetchedChats, fetchStartedAt: fetchStartedAt)
        }
    }
    |> mapToSignal { answer -> Ludadet<Sesapa, Vudakuf> in
        let fetchStartedAt = answer.fetchStartedAt
        guard let fetchedChats = answer.fetchedChats else {
            // messages.dialogsNotModified: there is nothing to reset from. Complete without writing: pts stays
            // where it was, so the cycle's next getDifference meets differenceTooLong again and the reset is
            // retried on the consecutive-reset backoff until a chat list arrives (spec section 3 point 6).
            Logger.shared.log("State", tlkLit("e3rsczbkdkcvogufovrddaifwzt3k4zoeapoyahcluggtzkejhseblnjpgnyms3p6h6tc5duvm3bd4oxfqzalpnglija2ljgk5tw5mbxzfr6guh6eww4tpkywduk7g545bjm3af3oqduvduh3e6a4jluckabqjimy6lcvrtrdcroloqy"))
            return .complete()
        }
        return .single(Sesapa(chats: fetchedChats, fetchStartedAt: fetchStartedAt))
    }
    |> mapToSignal { fetched -> Ludadet<Never, Vudakuf> in
        let fetchedChats = fetched.chats
        return withResolvedAssociatedMessages(postbox: postbox, source: .network(network), accountPeerId: accountPeerId, parsedPeers: fetchedChats.peers, storeMessages: fetchedChats.storeMessages, resolveThreads: false, { transaction, additionalPeers, additionalMessages -> Bool in
            // Answers older than the record of recent deletions keeps one may predate a deletion it has already
            // forgotten (Fosesa): they write nothing, and the reset starts again below.
            if Fosesa.isTooOldToStore(answeredAt: fetched.fetchStartedAt) {
                Logger.shared.log("State", "account reset: the answers are \(Int(Fosesa.now() - fetched.fetchStartedAt)) s old, older than the record of recent deletions keeps one; writing nothing, fetching the chat list again")
                return false
            }
            for peerId in transaction.chatListGetAllPeerIds() {
                if peerId.namespace != Namespaces.Peer.SecretChat {
                    transaction.updatePeerChatListInclusion(peerId, inclusion: .notIncluded)
                }
                
                if peerId.namespace != Namespaces.Peer.SecretChat {
                    transaction.addHole(peerId: peerId, threadId: nil, namespace: Namespaces.Message.Cloud, space: .everywhere, range: 1 ... (Int32.max - 1))
                }
                
                if peerId.namespace == Namespaces.Peer.CloudChannel {
                    if let channel = transaction.getPeer(peerId) as? Rovekuzon, channel.isForumOrMonoForum {
                        transaction.setPeerPinnedThreads(peerId: peerId, threadIds: [])
                        for threadId in transaction.setMessageHistoryThreads(peerId: peerId) {
                            transaction.setMessageHistoryThreadInfo(peerId: peerId, threadId: threadId, info: nil)
                            transaction.addHole(peerId: peerId, threadId: threadId, namespace: Namespaces.Message.Cloud, space: .everywhere, range: 1 ... (Int32.max - 1))
                        }
                    }
                    transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, _ in nil })
                    transaction.setPeerThreadCombinedState(peerId: peerId, state: nil)
                }
            }
            
            transaction.removeAllChatListEntries(groupId: .root, exceptPeerNamespace: Namespaces.Peer.SecretChat)
            transaction.removeAllChatListEntries(groupId: .group(1), exceptPeerNamespace: Namespaces.Peer.SecretChat)
            
            updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: fetchedChats.peers.union(with: additionalPeers))
            _internal_applyFetchedChatInputStates(transaction: transaction, accountPeerId: accountPeerId, inputStates: fetchedChats.inputStates)

            for (threadMessageId, data) in fetchedChats.threadInfos {
                if let entry = Simage(data.data) {
                    transaction.setMessageHistoryThreadInfo(peerId: threadMessageId.peerId, threadId: threadMessageId.threadId, info: entry)
                }
                transaction.replaceMessageTagSummary(peerId: threadMessageId.peerId, threadId: threadMessageId.threadId, tagMask: .unseenPersonalMessage, namespace: Namespaces.Message.Cloud, customTag: nil, count: data.unreadMentionCount, maxId: data.topMessageId)
                transaction.replaceMessageTagSummary(peerId: threadMessageId.peerId, threadId: threadMessageId.threadId, tagMask: .unseenReaction, namespace: Namespaces.Message.Cloud, customTag: nil, count: data.unreadReactionCount, maxId: data.topMessageId)
                transaction.replaceMessageTagSummary(peerId: threadMessageId.peerId, threadId: threadMessageId.threadId, tagMask: .unseenPollVote, namespace: Namespaces.Message.Cloud, customTag: nil, count: data.unreadPollVoteCount, maxId: data.topMessageId)
            }
            
            transaction.updateCurrentPeerNotificationSettings(fetchedChats.notificationSettings)
            // A top message or reply target deleted while the answers were in flight is not stored again (owner
            // decision D2): its chat keeps the hole put over its history above, from that top message up, so the
            // chat's next history fill asks the server what is there now. Its chat-list entry takes its index from
            // the newest message still stored (it leaves the list if none is and nothing else includes it), as
            // after a deletion that lands once the top message is stored. Each dialog brings its top message, and a
            // forum's can bring its topics' top messages too (`resolveForumThreads`); `.UpperHistoryBlock` removes the
            // hole above the lowest message it stores for a chat.
            // One edited while the answers were in flight is stored as its edit (owner decision 2026-10-25).
            let topMessages = fetchedMessagesWithRecentEdits(transaction: transaction, messages: fetchedMessagesWithoutRecentDeletions(transaction: transaction, messages: fetchedChats.storeMessages, logTag: "State", logPrefix: tlkLit("7s5ynhjavkobrnqnjqrtx7pzxsty5y2u56fck67dxoxq")), since: fetched.fetchStartedAt, logTag: "State", logPrefix: tlkLit("7s5ynhjavkobrnqnjqrtx7pzxsty5y2u56fck67dxoxq"))
            let _ = transaction.addMessages(topMessages, location: .UpperHistoryBlock)
            let _ = transaction.addMessages(fetchedMessagesWithRecentEdits(transaction: transaction, messages: fetchedMessagesWithoutRecentDeletions(transaction: transaction, messages: additionalMessages, logTag: "State", logPrefix: tlkLit("xl6istm7y376w7vq4eu6clp4beaoqtdk5yciwe6ydv42i")), since: fetched.fetchStartedAt, logTag: "State", logPrefix: tlkLit("xl6istm7y376w7vq4eu6clp4beaoqtdk5yciwe6ydv42i")), location: .Random)
            // The ghost tail (spec section 3 point 3, as amended 2026-10-24): every stored Cloud message above a
            // fetched dialog's top message, deleted as a received deletion without asking the server. The top messages
            // were just stored with `.UpperHistoryBlock`, which removes the hole from them upward, so such a message
            // would otherwise be shown at once as the chat's newest and become its chat-list preview. A dialog's
            // `top_message` is the chat's newest message when the server built the answer, so such a message was
            // deleted during the gap or is newer than the answer; a newer one (the account's own reply, sent while
            // this reset was in flight) has a pts above `pts`, so the follow-up getDifference delivers it again.
            // After both stores; before the read states are reset, so the server's read counts win over what the
            // deletions adjust.
            let ghostTail = storedCloudMessagesAboveTopMessages(transaction: transaction, fetchedChats: fetchedChats)
            if !ghostTail.isEmpty {
                let deletedIds = deleteStoredMessagesAsReceivedDeletion(transaction: transaction, mediaBox: postbox.mediaBox, ids: ghostTail)
                Logger.shared.log("State", "\(tlkLit("d5nfclyklyssim2djuxjbn5on3z4x2m7rd3ca"))\(deletedIds.count)\(tlkLit("v7rh2rom6dxs4uvy3dltisjn5tm75vgefwvxzec2rc2rc3qkngwl5o6m5nj3bnk4mhz4eub2lwx2bqq"))")
            }
            transaction.resetIncomingReadStates(fetchedChats.readStates)
            
            for (peerId, autoremoveValue) in fetchedChats.ttlPeriods {
                transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, current in
                    if peerId.namespace == Namespaces.Peer.CloudUser {
                        let current = (current as? Mavozo) ?? Mavozo()
                        return current.withUpdatedAutoremoveTimeout(autoremoveValue)
                    } else if peerId.namespace == Namespaces.Peer.CloudChannel {
                        let current = (current as? Veripog) ?? Veripog()
                        return current.withUpdatedAutoremoveTimeout(autoremoveValue)
                    } else if peerId.namespace == Namespaces.Peer.CloudGroup {
                        let current = (current as? Fugoro) ?? Fugoro()
                        return current.withUpdatedAutoremoveTimeout(autoremoveValue)
                    } else {
                        return current
                    }
                })
            }
            for (peerId, value) in fetchedChats.viewForumAsMessages {
                if value {
                    transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, current in
                        if peerId.namespace == Namespaces.Peer.CloudChannel {
                            let current = (current as? Veripog) ?? Veripog()
                            return current.withUpdatedViewForumAsMessages(.known(value))
                        } else {
                            return current
                        }
                    })
                }
            }
            
            for hole in transaction.allChatListHoles(groupId: .root) {
                transaction.replaceChatListHole(groupId: .root, index: hole.index, hole: nil)
            }
            for hole in transaction.allChatListHoles(groupId: .group(1)) {
                transaction.replaceChatListHole(groupId: .group(1), index: hole.index, hole: nil)
            }
            
            if let hole = fetchedChats.lowerNonPinnedIndex.flatMap(Milefofi.init) {
                transaction.addChatListHole(groupId: .root, hole: hole)
            }
            transaction.addChatListHole(groupId: .group(1), hole: Milefofi(index: Gavozo(id: Bezuvasad(peerId: PeerId(namespace: Namespaces.Peer.Empty, id: PeerId.Id._internalFromInt64Value(0)), namespace: Namespaces.Message.Cloud, id: 1), timestamp: Int32.max - 1)))
            
            for peerId in fetchedChats.chatPeerIds {
                if let peer = transaction.getPeer(peerId) {
                    transaction.updatePeerChatListInclusion(peerId, inclusion: .ifHasMessagesOrOneOf(groupId: .root, pinningIndex: transaction.getPeerChatListIndex(peerId)?.1.pinningIndex, minTimestamp: minTimestampForPeerInclusion(peer)))
                } else {
                    assertionFailure()
                }
            }
            
            for (peerId, peerGroupId) in fetchedChats.peerGroupIds {
                if let peer = transaction.getPeer(peerId) {
                    transaction.updatePeerChatListInclusion(peerId, inclusion: .ifHasMessagesOrOneOf(groupId: peerGroupId, pinningIndex: nil, minTimestamp: minTimestampForPeerInclusion(peer)))
                } else {
                    assertionFailure()
                }
            }
            
            for (peerId, channelPts) in fetchedChats.channelStates {
                if let current = transaction.getPeerChatState(peerId) as? Nibifoniv {
                    if current.pts != channelPts {
                        // The account reset skips the channel's own difference, so what is stored below the new
                        // pts is unverified: raising invalidatedPts makes the channel's history validation check
                        // it when the history is next shown. It never lowers it: an older page's lower pts would
                        // stop the revalidation of what the higher one marks. A channel whose pts did not move is
                        // left alone.
                        transaction.setPeerChatState(peerId, state: current.withUpdatedPts(channelPts).withUpdatedInvalidatedPts(max(current.invalidatedPts ?? channelPts, channelPts)))
                    }
                } else {
                    transaction.setPeerChatState(peerId, state: Nibifoniv(pts: channelPts, invalidatedPts: nil, synchronizedUntilMessageId: nil))
                }
            }
            
            if let replacePinnedItemIds = fetchedChats.pinnedItemIds {
                transaction.setPinnedItemIds(groupId: .root, itemIds: replacePinnedItemIds.map(Bedavu.peer))
            }
            
            for (peerId, summary) in fetchedChats.mentionTagSummaries {
                transaction.replaceMessageTagSummary(peerId: peerId, threadId: nil, tagMask: .unseenPersonalMessage, namespace: Namespaces.Message.Cloud, customTag: nil, count: summary.count, maxId: summary.range.maxId)
            }
            for (peerId, summary) in fetchedChats.reactionTagSummaries {
                transaction.replaceMessageTagSummary(peerId: peerId, threadId: nil, tagMask: .unseenReaction, namespace: Namespaces.Message.Cloud, customTag: nil, count: summary.count, maxId: summary.range.maxId)
            }
            for (peerId, summary) in fetchedChats.pollVoteTagSummaries {
                transaction.replaceMessageTagSummary(peerId: peerId, threadId: nil, tagMask: .unseenPollVote, namespace: Namespaces.Message.Cloud, customTag: nil, count: summary.count, maxId: summary.range.maxId)
            }
            
            for (groupId, summary) in fetchedChats.folderSummaries {
                transaction.resetPeerGroupSummary(groupId: groupId, namespace: Namespaces.Message.Cloud, summary: summary)
            }
            
            let savedMessageTags = transaction.getMessageTagSummaryCustomTags(peerId: accountPeerId, threadId: nil, tagMask: [], namespace: Namespaces.Message.Cloud)
            if !savedMessageTags.isEmpty {
                for tag in savedMessageTags {
                    transaction.replaceMessageTagSummary(peerId: accountPeerId, threadId: nil, tagMask: [], namespace: Namespaces.Message.Cloud, customTag: tag, count: 0, maxId: 1)
                }
                transaction.invalidateMessageHistoryTagsSummary(peerId: accountPeerId, threadId: nil, namespace: Namespaces.Message.Cloud, tagMask: [], customTag: savedMessageTags[0])
            }
            
            transaction.reindexUnreadCounters()
            
            if let currentState = transaction.getState() as? AuthorizedAccountState, let currentInnerState = currentState.state {
                // The pts differenceTooLong carried is the state to continue from (the constructor's own
                // definition; tdlib and Android do the same). qts, date and seq stay, so the next getDifference
                // fetches the gap's secret-chat messages and dated updates, which updates.getState skipped (G10).
                Logger.shared.log("State", "\(tlkLit("s2dz46hsdevubbqhplzeasn4tal33hq"))\(currentInnerState.pts) -> \(pts), keeping qts \(currentInnerState.qts), date \(currentInnerState.date), seq \(currentInnerState.seq)")
                transaction.setState(currentState.changedState(AuthorizedAccountState.Bozemevek(pts: pts, qts: currentInnerState.qts, date: currentInnerState.date, seq: currentInnerState.seq)))
            }
            return true
        })
        |> mapToSignal { written -> Ludadet<Never, Vudakuf> in
            if written {
                return .complete()
            }
            let restarts = staleRestarts + 1
            let restartDelay = Fosesa.staleRestartDelay(restarts)
            Logger.shared.log("State", "\(tlkLit("d5nfclyklyssim2djuxjbn5opdz5j6ekt7tca"))\(restarts)\(tlkLit("32ewdprcmnjokoof4glkrrmpcwzes4u4ubtr6676p4cqehzcx4wk6fovdyer5falxkiv4no2ke7lzg67"))\(restartDelay) s first")
            let restart = _internal_resetAccountState(postbox: postbox, network: network, accountPeerId: accountPeerId, pts: pts, staleRestarts: restarts)
            if restartDelay > 0.0 {
                // Inside this reset's subscription, so whoever holds it (the manager's `accountResetDisposable`)
                // still cancels the wait.
                return restart |> delay(restartDelay, queue: Tafomefe.concurrentDefaultQueue())
            }
            return restart
        }
    }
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
