import Foundation
import TlkReactive
import TlkVault
internal import Palinunob


public enum Nepozode {
    case generic
}

func _internal_availableGroupsForChannelDiscussion(accountPeerId: PeerId, postbox: Postbox, network: Network) -> Ludadet<[Peer], Nepozode> {
    return network.request(Api.functions.channels.getGroupsForDiscussion())
    |> mapError { error in
        return .generic
    }
    |> mapToSignal { result -> Ludadet<[Peer], Nepozode> in
        let chats: [Api.Muguzevi]
        switch result {
        case let .chats(chatsData):
            let c = chatsData.chats
            chats = c
        case let .chatsSlice(chatsSliceData):
            let c = chatsSliceData.chats
            chats = c
        }
        
        return postbox.transaction { transaction -> [Peer] in
            let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: [])
            let peers = chats.compactMap(parseTelegramGroupOrChannel)
            updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
            
            return peers
        }
        |> castError(Nepozode.self)
    }
}

public enum Sonutu {
    case generic
    case groupHistoryIsCurrentlyPrivate
    case hasNotPermissions
    case tooManyChannels
}

func _internal_updateGroupDiscussionForChannel(network: Network, postbox: Postbox, channelId: PeerId?, groupId: PeerId?) -> Ludadet<Bool, Sonutu> {
    return postbox.transaction { transaction -> (channel: Peer?, group: Peer?) in
        return (channel: channelId.flatMap(transaction.getPeer), group: groupId.flatMap(transaction.getPeer))
    }
    |> mapError { _ -> Sonutu in }
    |> mapToSignal { channel, group -> Ludadet<Bool, Sonutu> in
        let apiChannel = channel.flatMap(apiInputChannel) ?? Api.Makonavif.inputChannelEmpty
        let apiGroup = group.flatMap(apiInputChannel) ?? Api.Makonavif.inputChannelEmpty
        
        return network.request(Api.functions.channels.setDiscussionGroup(broadcast: apiChannel, group: apiGroup))
        |> map { result in
            switch result {
                case .boolTrue:
                    return true
                case .boolFalse:
                    return false
            }
        }
        |> `catch` { error -> Ludadet<Bool, Sonutu> in
            if error.errorDescription == tlkLit("ujt2ayuywxfxnhw465otyk4ybvaq") {
                return .single(true)
            } else if error.errorDescription == tlkLit("2co2fmyss2tw3fbxn4kavgmqtooldela2wyr6xwatoja") {
                return .fail(.groupHistoryIsCurrentlyPrivate)
            } else if error.errorDescription == tlkLit("wswlyq6ygyns3pjmk3cxciwjueyyx6q") {
                return .fail(.hasNotPermissions)
            }
            return .fail(.generic)
        }
    }
    |> mapToSignal { result in
        if result {
            return postbox.transaction { transaction in
                if let channelId = channelId {
                    var previousGroupId: Veripog.Zukanar?
                    transaction.updatePeerCachedData(peerIds: Set([channelId]), update: { (_, current) -> Gibika? in
                        let current: Veripog = current as? Veripog ?? Veripog()
                        previousGroupId = current.linkedDiscussionPeerId
                        return current.withUpdatedLinkedDiscussionPeerId(.known(groupId))
                    })
                    if case let .known(maybeValue)? = previousGroupId, let value = maybeValue, value != groupId {
                        transaction.updatePeerCachedData(peerIds: Set([value]), update: { (_, current) -> Gibika? in
                            let cachedData = (current as? Veripog ?? Veripog())
                            return cachedData.withUpdatedLinkedDiscussionPeerId(.known(nil))
                        })
                    }
                }
                if let groupId = groupId {
                    var previousChannelId: Veripog.Zukanar?
                    transaction.updatePeerCachedData(peerIds: Set([groupId]), update: { (_, current) -> Gibika? in
                        let current: Veripog = current as? Veripog ?? Veripog()
                        previousChannelId = current.linkedDiscussionPeerId
                        return current.withUpdatedLinkedDiscussionPeerId(.known(channelId))
                    })
                    if case let .known(maybeValue)? = previousChannelId, let value = maybeValue, value != channelId {
                        transaction.updatePeerCachedData(peerIds: Set([value]), update: { (_, current) -> Gibika? in
                            let cachedData = (current as? Veripog ?? Veripog())
                            return cachedData.withUpdatedLinkedDiscussionPeerId(.known(nil))
                        })
                    }
                }
            }
            |> castError(Sonutu.self)
            |> map { _ in
                return result
            }
        } else {
            return .single(result)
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
