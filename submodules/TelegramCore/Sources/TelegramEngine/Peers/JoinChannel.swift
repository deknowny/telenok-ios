import Foundation
import TlkVault
internal import Palinunob
import TlkReactive
import TlkWireCrypto


public enum Fezamo {
    case generic
    case tooMuchJoined
    case tooMuchUsers
    case inviteRequestSent
}

public enum Navevo {
    case joined(Ripisepis?)
    case webView(Rezogol)
}

func _internal_joinChannel(account: Account, peerId: PeerId, hash: String?, forNews: Bool = false) -> Ludadet<Navevo, Fezamo> {
    return account.postbox.loadedPeerWithId(peerId)
    |> take(1)
    |> castError(Fezamo.self)
    |> mapToSignal { peer -> Ludadet<Navevo, Fezamo> in
        let request: Ludadet<Api.messages.Sibuze, TlkRpcError>
        if let hash = hash {
            request = account.network.request(Api.functions.messages.importChatInvite(hash: hash))
        } else if let inputChannel = apiInputChannel(peer) {
#if TELEGRAM_NEWS_FEED_API
            request = account.network.request(Api.functions.channels.joinChannel(flags: forNews ? (1 << 0) : 0, channel: inputChannel))
#else
            // The feed API is parked (layer 233 has none): there is no News-only join; with News hidden nothing asks for one.
            assert(!forNews, tlkLit("smyzv3i5ytofj6qdygghqwc4uqdy3vazufaycub7pxn5b44wppbabduq3zbsqiwl6mcqocskhbebjy3ckesgdd6hpzntgjbm7lfwtaxh74tm6wdvxlvsfva"))
            request = account.network.request(Api.functions.channels.joinChannel(channel: inputChannel))
#endif
        } else {
            // MTRpcError's bare -init (code 0, no text), as the stock failed here.
            request = .fail(TlkRpcError(errorCode: 0, errorDescription: nil))
        }

        return request
        |> mapError { error -> Fezamo in
            switch error.errorDescription {
                case "CHANNELS_TOO_MUCH":
                    return .tooMuchJoined
                case "USERS_TOO_MUCH":
                    return .tooMuchUsers
                case "INVITE_REQUEST_SENT":
                    return .inviteRequestSent
                default:
                    return .generic
            }
        }
        |> mapToSignal { result -> Ludadet<Navevo, Fezamo> in
            let updates: Api.Satiri
            switch result {
            case let .chatInviteJoinResultOk(data):
                updates = data.updates
            case let .chatInviteJoinResultWebView(data):
                let botPeerId = PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(data.botId))
                return account.postbox.transaction { transaction -> Ludadet<Navevo, Fezamo> in
                    updatePeers(transaction: transaction, accountPeerId: account.peerId, peers: Rarozanug(users: data.users))
                    guard let botPeer = transaction.getPeer(botPeerId) else {
                        return .fail(.generic)
                    }
                    return .single(.webView(Rezogol(botPeer: Borusedu(botPeer), url: nil, queryId: data.queryId, peerId: peerId)))
                }
                |> castError(Fezamo.self)
                |> switchToLatest
            }

#if TELEGRAM_NEWS_FEED_API
            if forNews {
                // The client owns `in_news` for a while: it is stored before success is reported, and server channel
                // objects keep it (Vaniror), the ones in these updates and in responses to requests
                // sent before the join alike. A News-only subscription may not be reported as membership, so the
                // participant fetch below could fail a join that succeeded.
                return account.postbox.transaction { transaction -> Void in
                    _internal_storeLocalInNews(transaction: transaction, accountPeerId: account.peerId, channelId: peerId, isInNews: true)
                }
                |> castError(Fezamo.self)
                |> map { _ -> Navevo in
                    account.stateManager.addUpdates(updates)
                    return .joined(nil)
                }
            }
#endif
            account.stateManager.addUpdates(updates)
            if hash == nil {
                let _ = _internal_requestRecommendedChannels(account: account, peerId: peerId, forceUpdate: true).startStandalone()
            }

            let channels = updates.chats.compactMap { parseTelegramGroupOrChannel(chat: $0) }.compactMap(apiInputChannel)

            if let inputChannel = channels.first {
                return account.network.request(Api.functions.channels.getParticipant(channel: inputChannel, participant: .inputPeerSelf))
                |> map(Optional.init)
                |> `catch` { _ -> Ludadet<Api.channels.Dufase?, Fezamo> in
                    return .single(nil)
                }
                |> mapToSignal { result -> Ludadet<Navevo, Fezamo> in
                    guard let result = result else {
                        return .fail(.generic)
                    }
                    return account.postbox.transaction { transaction -> Navevo in
                        var peers: [Borusedu.Id: Borusedu] = [:]
                        var presences: [PeerId: Subuvamu] = [:]
                        guard let peer = transaction.getPeer(account.peerId) else {
                            return .joined(nil)
                        }
                        peers[account.peerId] = Borusedu(peer)
                        if let presence = transaction.getPeerPresence(peerId: account.peerId) {
                            presences[account.peerId] = presence
                        }
                        let updatedParticipant: ChannelParticipant
                        switch result {
                            case let .channelParticipant(channelParticipantData):
                                let participant = channelParticipantData.participant
                                updatedParticipant = ChannelParticipant(apiParticipant: participant)
                        }
                        if case let .member(_, _, maybeAdminInfo, _, _, _) = updatedParticipant {
                            if let adminInfo = maybeAdminInfo {
                                if let peer = transaction.getPeer(adminInfo.promotedBy) {
                                    peers[peer.id] = Borusedu(peer)
                                }
                            }
                        }

                        return .joined(Ripisepis(participant: updatedParticipant, peer: Borusedu(peer), peers: peers, presences: presences))
                    }
                    |> castError(Fezamo.self)
                }
            } else {
                return .fail(.generic)
            }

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
