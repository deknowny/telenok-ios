import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

/// Channel updates whose pts is checked here against the channel's state (`updateReadChannelInbox`
/// carries a pts too, not checked here: it is in +ReadStates and reaches `resetIncomingReadState` with its
/// pts, which the replay compares with the channel's stored pts), and the ones that ask for their channel
/// to be polled. What they ask for collects in `channelRecovery`.
extension Guzila {
    mutating func applyChannelTooLong(_ updateChannelTooLongData: Api.Segaviz.Qmbshaynehy) {
        let (channelId, channelPts) = (updateChannelTooLongData.channelId, updateChannelTooLongData.pts)
        let peerId = PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(channelId))
        if !channelRecovery.isPollRequested(peerId) {
            if let channelPts = channelPts, let channelState = state.channelStates[peerId], channelState.pts >= channelPts {
                Logger.shared.log("State", "channel \(peerId) (\((updatedState.peers[peerId] as? Rovekuzon)?.title ?? "nil")\(tlkLit("u27vpmjasl6rkbu4rr6ygbkltgk2pafmtaoywjmrqrr3cehwadzkqja"))")
            } else {
                channelRecovery.requestPoll(peerId, ptsHint: channelPts)
            }
        }
    }
    
    mutating func applyPinnedForumTopics(_ updatePinnedForumTopicsData: Api.Segaviz.Qaoj7l2mqfa) {
        if let order = updatePinnedForumTopicsData.order {
            updatedState.addUpdatePinnedTopicOrder(peerId: updatePinnedForumTopicsData.peer.peerId, threadIds: order.map(Int64.init))
        } else {
            let peerId = updatePinnedForumTopicsData.peer.peerId
            // The peer can be a bot-forum user, which cannot be polled or reset.
            if peerId.namespace == Namespaces.Peer.CloudChannel {
                channelRecovery.requestPoll(peerId, ptsHint: nil)
            }
        }
    }
    
    /// A forum topic's edit (a group's topics or a bot's). It carries no pts: in a group the topic's service message,
    /// when there is one, edits the same fields in its own channel update.
    mutating func applyEditForumTopic(_ updateEditForumTopicData: Api.Segaviz.Qzx3prlod43) {
        let components = forumTopicEditComponents(title: updateEditForumTopicData.title, iconEmojiId: updateEditForumTopicData.iconEmojiId, closed: updateEditForumTopicData.closed, hidden: updateEditForumTopicData.hidden)
        if !components.isEmpty {
            updatedState.addEditForumTopic(peerId: updateEditForumTopicData.peer.peerId, threadId: Int64(updateEditForumTopicData.topicId), components: components)
        }
    }

    mutating func applyDeleteChannelMessages(_ updateDeleteChannelMessagesData: Api.Segaviz.Qjb4ueij743) {
        let (channelId, messages, pts: pts, ptsCount) = (updateDeleteChannelMessagesData.channelId, updateDeleteChannelMessagesData.messages, updateDeleteChannelMessagesData.pts, updateDeleteChannelMessagesData.ptsCount)
        let peerId = PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(channelId))
        if let previousState = updatedState.channelStates[peerId] {
            if previousState.pts >= pts {
                Logger.shared.log("State", "channel \(peerId) (\((updatedState.peers[peerId] as? Rovekuzon)?.title ?? "nil")\(tlkLit("lsno3qhn5dl5fry2ewaezmnsviy7kd62hmx6owy"))")
            } else if previousState.pts + ptsCount == pts {
                updatedState.deleteMessages(messages.map({ Bezuvasad(peerId: peerId, namespace: Namespaces.Message.Cloud, id: $0) }))
                updatedState.updateChannelState(peerId, pts: pts)
            } else {
                if channelRecovery.markGap(peerId) {
                    Logger.shared.log("State", "channel \(peerId) (\((updatedState.peers[peerId] as? Rovekuzon)?.title ?? "nil")\(tlkLit("6slqxibgus2444ajv3bznur3dubfq"))\(previousState.pts) + \(ptsCount) != \(pts)")
                }
            }
        } else {
            channelRecovery.noteUnknownChannelState(peerId)
        }
    }
    
    mutating func applyEditChannelMessage(_ updateEditChannelMessageData: Api.Segaviz.Qlvhyeelrjm) {
        let (apiMessage, pts, ptsCount) = (updateEditChannelMessageData.message, updateEditChannelMessageData.pts, updateEditChannelMessageData.ptsCount)
        var peerIsForum = false
        if let peerId = apiMessage.peerId {
            peerIsForum = updatedState.isPeerForum(peerId: peerId)
        }
        if let message = Tulovuso(apiMessage: apiMessage, accountPeerId: accountPeerId, peerIsForum: peerIsForum), case let .Id(messageId) = message.id {
            let peerId = messageId.peerId
            if let previousState = updatedState.channelStates[peerId] {
                if previousState.pts >= pts {
                    Logger.shared.log("State", "channel \(peerId) (\((updatedState.peers[peerId] as? Rovekuzon)?.title ?? "nil")\(tlkLit("eikgwflyadpyuuqu7ibmcln6l5dp76rpvu5a"))")
                } else if previousState.pts + ptsCount == pts {
                    if let preCachedResources = apiMessage.preCachedResources {
                        for (resource, data) in preCachedResources {
                            updatedState.addPreCachedResource(resource, data: data)
                        }
                    }
                    if let preCachedStories = apiMessage.preCachedStories {
                        for (id, story) in preCachedStories {
                            updatedState.addPreCachedStory(id: id, story: story)
                        }
                    }
                    var attributes = message.attributes
                    attributes.append(Tupulalu(pts: pts))
                    updatedState.editMessage(messageId, message: message.withUpdatedAttributes(attributes))
                    updatedState.updateChannelState(peerId, pts: pts)
                } else {
                    if channelRecovery.markGap(peerId) {
                        Logger.shared.log("State", "channel \(peerId) (\((updatedState.peers[peerId] as? Rovekuzon)?.title ?? "nil")\(tlkLit("lsnpxt7n5tl5btqno2cu5ohxvyqkmwwcgarpmhq"))\(previousState.pts) + \(ptsCount) != \(pts)")
                    }
                }
            } else {
                channelRecovery.noteUnknownChannelState(peerId)
            }
        } else {
            Logger.shared.log("State", tlkLit("o7v5kx64hw4ox5pyw7rzfaj2efox4ukb5oxaoh4zhi7nldqv4xoq"))
        }
    }
    
    mutating func applyChannelWebPage(_ updateChannelWebPageData: Api.Segaviz.Qnfxxu2efly) {
        let (channelId, apiWebpage, pts, ptsCount) = (updateChannelWebPageData.channelId, updateChannelWebPageData.webpage, updateChannelWebPageData.pts, updateChannelWebPageData.ptsCount)
        let peerId = PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(channelId))
        if let previousState = updatedState.channelStates[peerId] {
            if previousState.pts >= pts {
            } else if previousState.pts + ptsCount == pts {
                switch apiWebpage {
                    case let .webPageEmpty(webPageEmptyData):
                        let (flags, id, url) = (webPageEmptyData.flags, webPageEmptyData.id, webPageEmptyData.url)
                        let _ = flags
                        let _ = url
                        updatedState.updateMedia(Fifumu(namespace: Namespaces.Media.CloudWebpage, id: id), media: nil)
                    default:
                        if let webpage = telegramMediaWebpageFromApiWebpage(apiWebpage) {
                            updatedState.updateMedia(webpage.webpageId, media: webpage)
                        }
                }

                updatedState.updateChannelState(peerId, pts: pts)
            } else {
                if channelRecovery.requestPoll(peerId, ptsHint: nil) {
                    Logger.shared.log("State", "channel \(peerId) (\((updatedState.peers[peerId] as? Rovekuzon)?.title ?? "nil")\(tlkLit("jz4mdq2tq3jueiwzb6dsez3ftk47siq2zp373qce"))\(previousState.pts) + \(ptsCount) != \(pts)")
                }
            }
        } else {
            channelRecovery.noteUnknownChannelState(peerId)
        }
    }
    
    mutating func applyNewChannelMessage(_ updateNewChannelMessageData: Api.Segaviz.Qd3cjnjz5ye) {
        let (apiMessage, pts, ptsCount) = (updateNewChannelMessageData.message, updateNewChannelMessageData.pts, updateNewChannelMessageData.ptsCount)
        var peerIsForum = false
        if let peerId = apiMessage.peerId {
            peerIsForum = updatedState.isPeerForum(peerId: peerId)
        }
        if let message = Tulovuso(apiMessage: apiMessage, accountPeerId: accountPeerId, peerIsForum: peerIsForum) {
            if let previousState = updatedState.channelStates[message.id.peerId] {
                if previousState.pts >= pts {
                    let messageText: String
                    if Logger.shared.redactSensitiveData {
                        messageText = "[[redacted]]"
                    } else {
                        messageText = message.text
                    }
                Logger.shared.log("State", "channel \(message.id.peerId) (\((updatedState.peers[message.id.peerId] as? Rovekuzon)?.title ?? "nil")\(tlkLit("33ci47hoa57q7gagfh5fcahpreckxhq"))\(message.id) (\(messageText))")
                } else if previousState.pts + ptsCount == pts {
                    if let preCachedResources = apiMessage.preCachedResources {
                        for (resource, data) in preCachedResources {
                            updatedState.addPreCachedResource(resource, data: data)
                        }
                    }
                    if let preCachedStories = apiMessage.preCachedStories {
                        for (id, story) in preCachedStories {
                            updatedState.addPreCachedStory(id: id, story: story)
                        }
                    }
                    var attributes = message.attributes
                    attributes.append(Tupulalu(pts: pts))
                    updatedState.addMessages([message.withUpdatedAttributes(attributes)], location: .UpperHistoryBlock)
                    updatedState.updateChannelState(message.id.peerId, pts: pts)
                    if case let .Id(id) = message.id {
                        updatedState.updateChannelSynchronizedUntilMessage(id.peerId, id: id.id)
                    }
                } else {
                    if channelRecovery.markGap(message.id.peerId) {
                        Logger.shared.log("State", "channel \(message.id.peerId) (\((updatedState.peers[message.id.peerId] as? Rovekuzon)?.title ?? "nil")\(tlkLit("33cja4xuaq7apekcphruou7uq4h2xhq"))\(previousState.pts) + \(ptsCount) != \(pts)")
                    }
                }
            } else {
                if channelRecovery.noteUnknownChannelState(message.id.peerId) {
                    Logger.shared.log("State", "channel \(message.id.peerId) (\((updatedState.peers[message.id.peerId] as? Rovekuzon)?.title ?? "nil")) state unknown")
                }
            }
        }
    }
    
    mutating func applyPinnedChannelMessages(_ updatePinnedChannelMessagesData: Api.Segaviz.Qwlupch3j44) {
        let (flags, channelId, messages, pts, ptsCount) = (updatePinnedChannelMessagesData.flags, updatePinnedChannelMessagesData.channelId, updatePinnedChannelMessagesData.messages, updatePinnedChannelMessagesData.pts, updatePinnedChannelMessagesData.ptsCount)
        let peerId = PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(channelId))
        if let previousState = updatedState.channelStates[peerId] {
            if previousState.pts >= pts {
                Logger.shared.log("State", "channel \(peerId) (\((updatedState.peers[peerId] as? Rovekuzon)?.title ?? "nil")\(tlkLit("7wsvoc2oagw5iotqplfiudzgbdfeowz2qkt6eizxc7ymuq6h5v4zq"))")
            } else if previousState.pts + ptsCount == pts {
                let channelPeerId = PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(channelId))
                updatedState.updateMessagesPinned(ids: messages.map { id in
                    Bezuvasad(peerId: channelPeerId, namespace: Namespaces.Message.Cloud, id: id)
                }, pinned: (flags & (1 << 0)) != 0)
                updatedState.updateChannelState(peerId, pts: pts)
            } else {
                if channelRecovery.markGap(peerId) {
                    Logger.shared.log("State", "channel \(peerId) (\((updatedState.peers[peerId] as? Rovekuzon)?.title ?? "nil")\(tlkLit("wt4jlgz3vkgvzzafli2tzmf6vw555m2n7hmt45pixp6a"))\(previousState.pts) + \(ptsCount) != \(pts)")
                }
            }
        } else {
            channelRecovery.noteUnknownChannelState(peerId)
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
