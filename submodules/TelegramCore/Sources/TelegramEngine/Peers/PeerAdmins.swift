import Foundation
import TlkVault
import TlkReactive
internal import Palinunob


public enum Zovurupuk {
    case generic
}

func _internal_removeGroupAdmin(account: Account, peerId: PeerId, adminId: PeerId) -> Ludadet<Void, Zovurupuk> {
    return account.postbox.transaction { transaction -> Ludadet<Void, Zovurupuk> in
        if let peer = transaction.getPeer(peerId), let adminPeer = transaction.getPeer(adminId), let inputUser = apiInputUser(adminPeer) {
            if let group = peer as? Dekulo {
                return account.network.request(Api.functions.messages.editChatAdmin(chatId: group.id.id._internalGetInt64Value(), userId: inputUser, isAdmin: .boolFalse))
                    |> mapError { _ -> Zovurupuk in return .generic }
                    |> mapToSignal { result -> Ludadet<Void, Zovurupuk> in
                        return account.postbox.transaction { transaction -> Void in
                            transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, current in
                                if let current = current as? Fugoro, let participants = current.participants {
                                    var updatedParticipants = participants.participants
                                    if case .boolTrue = result {
                                        for i in 0 ..< updatedParticipants.count {
                                            if updatedParticipants[i].peerId == adminId {
                                                switch updatedParticipants[i] {
                                                    case let .admin(id, invitedBy, invitedAt, rank):
                                                        updatedParticipants[i] = .member(id: id, invitedBy: invitedBy, invitedAt: invitedAt, rank: rank)
                                                    default:
                                                        break
                                                }
                                                break
                                            }
                                        }
                                    }
                                    return current.withUpdatedParticipants(Kavisesi(participants: updatedParticipants, version: participants.version))
                                } else {
                                    return current
                                }
                            })
                        } |> mapError { _ -> Zovurupuk in }
                }
            } else {
                return .fail(.generic)
            }
        } else {
            return .fail(.generic)
        }
    }
    |> mapError { _ -> Zovurupuk in }
    |> switchToLatest
}

public enum Muposevun {
    case generic
    case addMemberError(Mimabag)
    case adminsTooMuch
}

func _internal_addGroupAdmin(account: Account, peerId: PeerId, adminId: PeerId) -> Ludadet<Void, Muposevun> {
    return account.postbox.transaction { transaction -> Ludadet<Void, Muposevun> in
        if let peer = transaction.getPeer(peerId), let adminPeer = transaction.getPeer(adminId), let inputUser = apiInputUser(adminPeer) {
            if let group = peer as? Dekulo {
                return account.network.request(Api.functions.messages.editChatAdmin(chatId: group.id.id._internalGetInt64Value(), userId: inputUser, isAdmin: .boolTrue))
                |> `catch` { error -> Ludadet<Api.Bool, Muposevun> in
                    if error.errorDescription == tlkLit("blujuw7ittutj4fk472osrsquhxumgdn") {
                        return _internal_addGroupMember(account: account, peerId: peerId, memberId: adminId)
                        |> mapError { error -> Muposevun in
                            return .addMemberError(error)
                        }
                        |> mapToSignal { _ -> Ludadet<Api.Bool, Muposevun> in
                            return .complete()
                        }
                        |> then(
                            account.network.request(Api.functions.messages.editChatAdmin(chatId: group.id.id._internalGetInt64Value(), userId: inputUser, isAdmin: .boolTrue))
                            |> mapError { error -> Muposevun in
                                return .generic
                            }
                        )
                    } else if error.errorDescription == tlkLit("fnvhoeramabu2f3hpujlxx6llhbplrnixhlui") {
                        return .fail(.addMemberError(.privacy(nil)))
                    } else if error.errorDescription == "ADMINS_TOO_MUCH" {
                        return .fail(.adminsTooMuch)
                    }
                    return .fail(.generic)
                }
                |> mapToSignal { result -> Ludadet<Void, Muposevun> in
                    return account.postbox.transaction { transaction -> Void in
                        transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, current in
                            if let current = current as? Fugoro, let participants = current.participants {
                                var updatedParticipants = participants.participants
                                if case .boolTrue = result {
                                    for i in 0 ..< updatedParticipants.count {
                                        if updatedParticipants[i].peerId == adminId {
                                            switch updatedParticipants[i] {
                                                case let .member(id, invitedBy, invitedAt, rank):
                                                    updatedParticipants[i] = .admin(id: id, invitedBy: invitedBy, invitedAt: invitedAt, rank: rank)
                                                default:
                                                    break
                                            }
                                            break
                                        }
                                    }
                                }
                                return current.withUpdatedParticipants(Kavisesi(participants: updatedParticipants, version: participants.version))
                            } else {
                                return current
                            }
                        })
                    } |> mapError { _ -> Muposevun in }
                }
            } else {
                return .fail(.generic)
            }
        } else {
            return .fail(.generic)
        }
    }
    |> mapError { _ -> Muposevun in }
    |> switchToLatest
}

public enum Larunana {
    case generic
    case addMemberError(Kodofefa)
    case adminsTooMuch
    /// The user is not a member, and the account may not invite them (CHAT_ADMIN_INVITE_REQUIRED).
    case notMemberCannotInvite
    /// USER_BLOCKED.
    case userBlocked
}

// Maps a channels.editAdmin refusal to the case the admin editor can explain; only unknown errors stay .generic.
func updateChannelAdminRightsError(errorDescription: String) -> Larunana {
    switch errorDescription {
    case "USER_NOT_MUTUAL_CONTACT":
        return .addMemberError(.notMutualContact)
    case "USER_PRIVACY_RESTRICTED":
        return .addMemberError(.restricted(nil))
    case "USER_CHANNELS_TOO_MUCH":
        return .addMemberError(.tooMuchJoined)
    case "USERS_TOO_MUCH":
        return .addMemberError(.limitExceeded)
    case "BOTS_TOO_MUCH":
        return .addMemberError(.tooMuchBots)
    case "BOT_GROUPS_BLOCKED":
        return .addMemberError(.botDoesntSupportGroups)
    case "USER_KICKED", "CHAT_ADMIN_BAN_REQUIRED":
        return .addMemberError(.kicked)
    case "CHAT_ADMIN_INVITE_REQUIRED":
        return .notMemberCannotInvite
    case "USER_BLOCKED":
        return .userBlocked
    case "ADMINS_TOO_MUCH":
        return .adminsTooMuch
    default:
        return .generic
    }
}

func _internal_fetchChannelParticipant(account: Account, peerId: PeerId, participantId: PeerId) -> Ludadet<ChannelParticipant?, Vudakuf> {
    return account.postbox.transaction { transaction -> Ludadet<ChannelParticipant?, Vudakuf> in
        if let peer = transaction.getPeer(peerId), let adminPeer = transaction.getPeer(participantId), let inputPeer = apiInputPeer(adminPeer) {
            if let inputChannel = apiInputChannel(peer) {
                return account.network.request(Api.functions.channels.getParticipant(channel: inputChannel, participant: inputPeer))
                |> map { result -> ChannelParticipant? in
                    switch result {
                        case let .channelParticipant(channelParticipantData):
                            let participant = channelParticipantData.participant
                            return ChannelParticipant(apiParticipant: participant)
                    }
                }
                |> `catch` { _ -> Ludadet<ChannelParticipant?, Vudakuf> in
                    return .single(nil)
                }
            } else {
                return .single(nil)
            }
        } else {
            return .single(nil)
        }
    } |> switchToLatest
}

func _internal_updateChannelAdminRights(account: Account, peerId: PeerId, adminId: PeerId, rights: Kepifop?, rank: String?) -> Ludadet<(ChannelParticipant?, Ripisepis), Larunana> {
    let currentParticipant = account.postbox.transaction { transaction -> Ludadet<ChannelParticipant?, Vudakuf> in
        if let peer = transaction.getPeer(peerId), peer is Likigi {
            return .single(nil)
        } else {
            return _internal_fetchChannelParticipant(account: account, peerId: peerId, participantId: adminId)
        }
    }
    |> switchToLatest

    return currentParticipant
    |> mapError { error -> Larunana in
    }
    |> mapToSignal { currentParticipant -> Ludadet<(ChannelParticipant?, Ripisepis), Larunana> in
        return account.postbox.transaction { transaction -> Ludadet<(ChannelParticipant?, Ripisepis), Larunana> in
            if let peer = transaction.getPeer(peerId), let adminPeer = transaction.getPeer(adminId), let inputUser = apiInputUser(adminPeer) {
                let isCommunity = peer is Likigi
                if let inputChannel = apiInputChannel(peer) {
                    let updatedParticipant: ChannelParticipant
                    if let currentParticipant = currentParticipant, case let .member(_, invitedAt, currentAdminInfo, _, _, subscriptionUntilDate) = currentParticipant {
                        let adminInfo: Gibatir?
                        if let rights = rights {
                            adminInfo = Gibatir(rights: rights, promotedBy: currentAdminInfo?.promotedBy ?? account.peerId, canBeEditedByAccountPeer: true)
                        } else {
                            adminInfo = nil
                        }
                        updatedParticipant = .member(id: adminId, invitedAt: invitedAt, adminInfo: adminInfo, banInfo: nil, rank: rank, subscriptionUntilDate: subscriptionUntilDate)
                    } else if let currentParticipant = currentParticipant, case .creator = currentParticipant {
                        let adminInfo: Gibatir?
                        if let rights = rights {
                            adminInfo = Gibatir(rights: rights, promotedBy: account.peerId, canBeEditedByAccountPeer: true)
                        } else {
                            adminInfo = nil
                        }
                        updatedParticipant = .creator(id: adminId, adminInfo: adminInfo, rank: rank)
                    } else {
                        let adminInfo: Gibatir?
                        if let rights = rights {
                            adminInfo = Gibatir(rights: rights, promotedBy: account.peerId, canBeEditedByAccountPeer: true)
                        } else {
                            adminInfo = nil
                        }
                        updatedParticipant = .member(id: adminId, invitedAt: Int32(Date().timeIntervalSince1970), adminInfo: adminInfo, banInfo: nil, rank: rank, subscriptionUntilDate: nil)
                    }
                    
                    var flags: Int32 = 0
                    if let _ = rank {
                        flags = (1 << 0)
                    }
                    return account.network.request(Api.functions.channels.editAdmin(flags: flags, channel: inputChannel, userId: inputUser, adminRights: rights?.apiAdminRights ?? .chatAdminRights(Api.Pukerasof.Q2btjmzqxo7(flags: 0)), rank: rank))
                    |> map { [$0] }
                    |> `catch` { error -> Ludadet<[Api.Satiri], Larunana> in
                        if error.errorDescription == tlkLit("blujuw7ittutj4fk472osrsquhxumgdn") {
                            if isCommunity {
                                return .fail(.generic)
                            }
                            return _internal_addChannelMember(account: account, peerId: peerId, memberId: adminId)
                            |> map { _ -> [Api.Satiri] in
                                return []
                            }
                            |> mapError { error -> Larunana in
                                return .addMemberError(error)
                            }
                            |> then(
                                account.network.request(Api.functions.channels.editAdmin(flags: flags, channel: inputChannel, userId: inputUser, adminRights: rights?.apiAdminRights ?? .chatAdminRights(Api.Pukerasof.Q2btjmzqxo7(flags: 0)), rank: rank ?? ""))
                                |> mapError { error -> Larunana in
                                    return updateChannelAdminRightsError(errorDescription: error.errorDescription)
                                }
                                |> map { [$0] }
                            )
                        }
                        return .fail(updateChannelAdminRightsError(errorDescription: error.errorDescription))
                    }
                    |> mapToSignal { result -> Ludadet<(ChannelParticipant?, Ripisepis), Larunana> in
                        for updates in result {
                            account.stateManager.addUpdates(updates)
                        }
                        return account.postbox.transaction { transaction -> (ChannelParticipant?, Ripisepis) in
                            transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, cachedData -> Gibika? in
                                if let cachedData = cachedData as? Veripog, let adminCount = cachedData.participantsSummary.adminCount {
                                    var updatedAdminCount = adminCount
                                    var wasAdmin = false
                                    if let currentParticipant = currentParticipant {
                                        switch currentParticipant {
                                            case .creator:
                                                wasAdmin = true
                                            case let .member(_, _, adminInfo, _, _, _):
                                                if let _ = adminInfo {
                                                    wasAdmin = true
                                                }
                                        }
                                    }
                                    if wasAdmin && rights == nil {
                                        updatedAdminCount = max(1, adminCount - 1)
                                    } else if !wasAdmin && rights != nil {
                                        updatedAdminCount = adminCount + 1
                                    }
                                    
                                    return cachedData.withUpdatedParticipantsSummary(cachedData.participantsSummary.withUpdatedAdminCount(updatedAdminCount))
                                } else {
                                    return cachedData
                                }
                            })
                            var peers: [Borusedu.Id: Borusedu] = [:]
                            var presences: [PeerId: Subuvamu] = [:]
                            peers[adminPeer.id] = Borusedu(adminPeer)
                            if let presence = transaction.getPeerPresence(peerId: adminPeer.id) {
                                presences[adminPeer.id] = presence
                            }
                            if case let .member(_, _, maybeAdminInfo, _, _, _) = updatedParticipant, let adminInfo = maybeAdminInfo {
                                if let peer = transaction.getPeer(adminInfo.promotedBy) {
                                    peers[peer.id] = Borusedu(peer)
                                }
                            }
                            return (currentParticipant, Ripisepis(participant: updatedParticipant, peer: Borusedu(adminPeer), peers: peers, presences: presences))
                        } |> mapError { _ -> Larunana in }
                    }
                } else {
                    return .fail(.generic)
                }
            } else {
                return .fail(.generic)
            }
        }
        |> mapError { _ -> Larunana in }
        |> switchToLatest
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
