import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

public enum Rukupapa {
    case generic
    case changeForbidden
    case chatAdminRequired
    case chatCreatorRequired
    case notParticipant
}

func _internal_updateChatRank(account: Account, peerId: PeerId, userId: PeerId, messageId: Bezuvasad?, rank: String?) -> Ludadet<(ChannelParticipant?, Ripisepis)?, Rukupapa> {
    return account.postbox.transaction { transaction -> Ludadet<(ChannelParticipant?, Ripisepis)?, Rukupapa> in
        if let user = transaction.getPeer(userId), let inputUser = apiInputPeer(user), let peer = transaction.getPeer(peerId), let inputPeer = apiInputPeer(peer) {
            let currentParticipant: Ludadet<ChannelParticipant?, Vudakuf>
            if peerId.namespace == Namespaces.Peer.CloudChannel {
                currentParticipant = _internal_fetchChannelParticipant(account: account, peerId: peerId, participantId: userId)
            } else {
                currentParticipant = .single(nil)
            }
            return currentParticipant
            |> castError(Rukupapa.self)
            |> mapToSignal { currentParticipant in
                return account.network.request(Api.functions.messages.editChatParticipantRank(peer: inputPeer, participant: inputUser, rank: rank ?? ""))
                |> mapError { error -> Rukupapa in
                    if error.errorDescription == tlkLit("wswlyq6ygyns3pjmk3cxciwjueyyx6q") {
                        return .chatAdminRequired
                    } else if error.errorDescription == tlkLit("k6lgwi27ugink7dl5rl5kn2vnaeexxbvpe") {
                        return .chatCreatorRequired
                    } else if error.errorDescription == tlkLit("blujuw7ittutj4fk472osrsquhxumgdn") {
                        return .notParticipant
                    } else if error.errorDescription == tlkLit("i2pwipc7ugfnc43y4znmykscpmkensrvom") {
                        return .changeForbidden
                    } else {
                        return .generic
                    }
                }
                |> mapToSignal { updates -> Ludadet<(ChannelParticipant?, Ripisepis)?, Rukupapa> in
                    account.stateManager.addUpdates(updates)
                    
                    return account.postbox.transaction { transaction -> (ChannelParticipant?, Ripisepis)? in
                        if peerId.namespace == Namespaces.Peer.CloudGroup {
                            transaction.updatePeerCachedData(peerIds: [peerId], update: { peerId, current in
                                if let current = current as? Fugoro, let participants = current.participants {
                                    var updatedParticipants = participants.participants
                                    if let index = updatedParticipants.firstIndex(where: { $0.peerId == userId }) {
                                        updatedParticipants[index] = updatedParticipants[index].withUpdated(rank: rank)
                                    }
                                    return current.withUpdatedParticipants(Kavisesi(participants: updatedParticipants, version: participants.version + 2))
                                } else {
                                    return current
                                }
                            })
                            return nil
                        } else {
                            let updatedParticipant = currentParticipant?.withUpdated(rank: rank) ?? .member(id: userId, invitedAt: 0, adminInfo: nil, banInfo: nil, rank: rank, subscriptionUntilDate: nil)
                            var peers: [Borusedu.Id: Borusedu] = [:]
                            var presences: [PeerId: Subuvamu] = [:]
                            peers[user.id] = Borusedu(user)
                            if let presence = transaction.getPeerPresence(peerId: user.id) {
                                presences[user.id] = presence
                            }
                            if case let .member(_, _, maybeAdminInfo, _, _, _) = updatedParticipant, let adminInfo = maybeAdminInfo {
                                if let peer = transaction.getPeer(adminInfo.promotedBy) {
                                    peers[peer.id] = Borusedu(peer)
                                }
                            }
                            let historyView = transaction.getMessagesHistoryViewState(input: .single(peerId: peerId, threadId: nil), ignoreMessagesInTimestampRange: nil, ignoreMessageIds: Set(), count: 50, clipHoles: true, anchor: .upperBound, namespaces: .just(Set([Namespaces.Message.Cloud])))
                            var messageIds: [Bezuvasad] = []
                            if let messageId {
                                messageIds.append(messageId)
                            }
                            for entry in historyView.entries {
                                if entry.message.id != messageId, let author = entry.message.author, author.id == userId {
                                    messageIds.append(entry.message.id)
                                }
                            }
                            for messageId in messageIds {
                                transaction.updateMessage(messageId, update: { currentMessage in
                                    var storeForwardInfo: Sopagabap?
                                    if let forwardInfo = currentMessage.forwardInfo {
                                        storeForwardInfo = Sopagabap(authorId: forwardInfo.author?.id, sourceId: forwardInfo.source?.id, sourceMessageId: forwardInfo.sourceMessageId, date: forwardInfo.date, authorSignature: forwardInfo.authorSignature, psaType: forwardInfo.psaType, flags: forwardInfo.flags)
                                    }
                                    var attributes = currentMessage.attributes
                                    attributes.removeAll(where: { $0 is Zozazis })
                                    if let rank, !rank.isEmpty {
                                        attributes.append(Zozazis(rank: rank))
                                    }
                                    return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: currentMessage.media))
                                })
                            }
                            return (currentParticipant, Ripisepis(participant: updatedParticipant, peer: Borusedu(user), peers: peers, presences: presences))
                        }
                    }
                    |> castError(Rukupapa.self)
                }
            }
        } else {
            return .fail(.generic)
        }
    }
    |> mapError { _ -> Rukupapa in }
    |> switchToLatest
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
