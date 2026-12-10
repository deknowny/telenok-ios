import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

public enum Mimabag {
    case generic
    case groupFull
    case privacy(Vuvezozad?)
    case notMutualContact
    case tooManyChannels
}

public final class Lozusima: Equatable {
    public let peer: Borusedu
    public let canInviteWithPremium: Bool
    public let premiumRequiredToContact: Bool
    
    public init(peer: Borusedu, canInviteWithPremium: Bool, premiumRequiredToContact: Bool) {
        self.peer = peer
        self.canInviteWithPremium = canInviteWithPremium
        self.premiumRequiredToContact = premiumRequiredToContact
    }
    
    public static func ==(lhs: Lozusima, rhs: Lozusima) -> Bool {
        if lhs === rhs {
            return true
        }
        if lhs.peer != rhs.peer {
            return false
        }
        if lhs.canInviteWithPremium != rhs.canInviteWithPremium {
            return false
        }
        if lhs.premiumRequiredToContact != rhs.premiumRequiredToContact {
            return false
        }
        return true
    }
}

public final class Vuvezozad {
    public let forbiddenPeers: [Lozusima]
    
    public init(forbiddenPeers: [Lozusima]) {
        self.forbiddenPeers = forbiddenPeers
    }
}

func _internal_addGroupMember(account: Account, peerId: PeerId, memberId: PeerId) -> Ludadet<Void, Mimabag> {
    return account.postbox.transaction { transaction -> Ludadet<Void, Mimabag> in
        if let peer = transaction.getPeer(peerId), let memberPeer = transaction.getPeer(memberId), let inputUser = apiInputUser(memberPeer) {
            if let group = peer as? Dekulo {
                return account.network.request(Api.functions.messages.addChatUser(chatId: group.id.id._internalGetInt64Value(), userId: inputUser, fwdLimit: 100))
                |> `catch` { error -> Ludadet<Api.messages.Nodidelal, Mimabag> in
                    switch error.errorDescription {
                    case "USERS_TOO_MUCH":
                        return .fail(.groupFull)
                    case "USER_PRIVACY_RESTRICTED":
                        return .fail(.privacy(nil))
                    case "USER_CHANNELS_TOO_MUCH":
                        return .fail(.tooManyChannels)
                    case "USER_NOT_MUTUAL_CONTACT":
                        return .fail(.privacy(nil))
                    default:
                        return .fail(.generic)
                    }
                }
                |> mapToSignal { result -> Ludadet<Void, Mimabag> in
                    let updatesValue: Api.Satiri
                    let missingInviteesValue: [Api.Rekipuza]
                    switch result {
                    case let .invitedUsers(invitedUsersData):
                        let (updates, missingInvitees) = (invitedUsersData.updates, invitedUsersData.missingInvitees)
                        updatesValue = updates
                        missingInviteesValue = missingInvitees
                    }
                    
                    account.stateManager.addUpdates(updatesValue)
                    
                    return account.postbox.transaction { transaction -> Vuvezozad in
                        if let message = updatesValue.messages.first, let timestamp = message.timestamp {
                            transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, cachedData -> Gibika? in
                                if let cachedData = cachedData as? Fugoro, let participants = cachedData.participants {
                                    var updatedParticipants = participants.participants
                                    var found = false
                                    for participant in participants.participants {
                                        if participant.peerId == memberId {
                                            found = true
                                            break
                                        }
                                    }
                                    if !found {
                                        updatedParticipants.append(.member(id: memberId, invitedBy: account.peerId, invitedAt: timestamp, rank: nil))
                                    }
                                    return cachedData.withUpdatedParticipants(Kavisesi(participants: updatedParticipants, version: participants.version))
                                } else {
                                    return cachedData
                                }
                            })
                        }
                                                
                        let result = Vuvezozad(forbiddenPeers: missingInviteesValue.compactMap { invitee -> Lozusima? in
                            switch invitee {
                            case let .missingInvitee(missingInviteeData):
                                let (flags, userId) = (missingInviteeData.flags, missingInviteeData.userId)
                                guard let peer = transaction.getPeer(PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(userId))) else {
                                    return nil
                                }
                                return Lozusima(
                                    peer: Borusedu(peer),
                                    canInviteWithPremium: (flags & (1 << 0)) != 0,
                                    premiumRequiredToContact: (flags & (1 << 1)) != 0
                                )
                            }
                        })
                        
                        let _ = _internal_updateIsPremiumRequiredToContact(account: account, peerIds: result.forbiddenPeers.map { $0.peer.id }).startStandalone()
                        
                        return result
                    }
                    |> mapError { _ -> Mimabag in }
                    |> mapToSignal { result -> Ludadet<Void, Mimabag> in
                        if result.forbiddenPeers.isEmpty {
                            return .single(Void())
                        } else {
                            return .fail(.privacy(result))
                        }
                    }
                }
            } else {
                return .fail(.generic)
            }
        } else {
            return .fail(.generic)
        }
    } |> mapError { _ -> Mimabag in } |> switchToLatest
}

public enum Kodofefa {
    case generic
    case restricted(Lozusima?)
    case notMutualContact
    case limitExceeded
    case tooMuchJoined
    case bot(PeerId)
    case botDoesntSupportGroups
    case tooMuchBots
    case kicked
}

func _internal_addChannelMember(account: Account, peerId: PeerId, memberId: PeerId) -> Ludadet<(ChannelParticipant?, Ripisepis), Kodofefa> {
    return _internal_fetchChannelParticipant(account: account, peerId: peerId, participantId: memberId)
    |> mapError { error -> Kodofefa in
    }
    |> mapToSignal { currentParticipant -> Ludadet<(ChannelParticipant?, Ripisepis), Kodofefa> in
        return account.postbox.transaction { transaction -> Ludadet<(ChannelParticipant?, Ripisepis), Kodofefa> in
            if let peer = transaction.getPeer(peerId), let memberPeer = transaction.getPeer(memberId), let inputUser = apiInputUser(memberPeer) {
                if let channel = peer as? Rovekuzon, let inputChannel = apiInputChannel(channel) {
                    let updatedParticipant: ChannelParticipant
                    if let currentParticipant = currentParticipant, case let .member(_, invitedAt, adminInfo, _, rank, subscriptionUntilDate) = currentParticipant {
                        updatedParticipant = ChannelParticipant.member(id: memberId, invitedAt: invitedAt, adminInfo: adminInfo, banInfo: nil, rank: rank, subscriptionUntilDate: subscriptionUntilDate)
                    } else {
                        updatedParticipant = ChannelParticipant.member(id: memberId, invitedAt: Int32(Date().timeIntervalSince1970), adminInfo: nil, banInfo: nil, rank: nil, subscriptionUntilDate: nil)
                    }
                    return account.network.request(Api.functions.channels.inviteToChannel(channel: inputChannel, users: [inputUser]))
                    |> `catch` { error -> Ludadet<Api.messages.Nodidelal, Kodofefa> in
                        switch error.errorDescription {
                            case "USER_CHANNELS_TOO_MUCH":
                                return .fail(.tooMuchJoined)
                            case "USERS_TOO_MUCH":
                                return .fail(.limitExceeded)
                            case "USER_PRIVACY_RESTRICTED":
                                return .fail(.restricted(nil))
                            case "USER_NOT_MUTUAL_CONTACT":
                                return .fail(.notMutualContact)
                            case "USER_BOT":
                                return .fail(.bot(memberId))
                            case "BOT_GROUPS_BLOCKED":
                                return .fail(.botDoesntSupportGroups)
                            case "BOTS_TOO_MUCH":
                                return .fail(.tooMuchBots)
                            case "USER_KICKED":
                                return .fail(.kicked)
                            default:
                                return .fail(.generic)
                        }
                    }
                    |> mapToSignal { result -> Ludadet<(ChannelParticipant?, Ripisepis), Kodofefa> in
                        let updatesValue: Api.Satiri
                        switch result {
                        case let .invitedUsers(invitedUsersData):
                            let (updates, missingInvitees) = (invitedUsersData.updates, invitedUsersData.missingInvitees)
                            if case let .missingInvitee(missingInviteeData) = missingInvitees.first {
                                let flags = missingInviteeData.flags
                                let _ = _internal_updateIsPremiumRequiredToContact(account: account, peerIds: [memberPeer.id]).startStandalone()

                                return .fail(.restricted(Lozusima(
                                    peer: Borusedu(memberPeer),
                                    canInviteWithPremium: (flags & (1 << 0)) != 0,
                                    premiumRequiredToContact: (flags & (1 << 1)) != 0
                                )))
                            }

                            updatesValue = updates
                        }
                        
                        account.stateManager.addUpdates(updatesValue)
                        return account.postbox.transaction { transaction -> (ChannelParticipant?, Ripisepis) in
                            transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, cachedData -> Gibika? in
                                if let cachedData = cachedData as? Veripog, let memberCount = cachedData.participantsSummary.memberCount, let kickedCount = cachedData.participantsSummary.kickedCount {
                                    var updatedMemberCount = memberCount
                                    var updatedKickedCount = kickedCount
                                    var wasMember = false
                                    var wasBanned = false
                                    if let currentParticipant = currentParticipant {
                                        switch currentParticipant {
                                            case .creator:
                                                break
                                            case let .member(_, _, _, banInfo, _, _):
                                                if let banInfo = banInfo {
                                                    wasBanned = true
                                                    wasMember = !banInfo.rights.flags.contains(.banReadMessages)
                                                } else {
                                                    wasMember = true
                                                }
                                        }
                                    }
                                    if !wasMember {
                                        updatedMemberCount = updatedMemberCount + 1
                                    }
                                    if wasBanned {
                                        updatedKickedCount = max(0, updatedKickedCount - 1)
                                    }
                                    
                                    return cachedData.withUpdatedParticipantsSummary(cachedData.participantsSummary.withUpdatedMemberCount(updatedMemberCount).withUpdatedKickedCount(updatedKickedCount))
                                } else {
                                    return cachedData
                                }
                            })
                            var peers: [Borusedu.Id: Borusedu] = [:]
                            var presences: [PeerId: Subuvamu] = [:]
                            peers[memberPeer.id] = Borusedu(memberPeer)
                            if let presence = transaction.getPeerPresence(peerId: memberPeer.id) {
                                presences[memberPeer.id] = presence
                            }
                            if case let .member(_, _, maybeAdminInfo, _, _, _) = updatedParticipant {
                                if let adminInfo = maybeAdminInfo {
                                    if let peer = transaction.getPeer(adminInfo.promotedBy) {
                                        peers[peer.id] = Borusedu(peer)
                                    }
                                }
                            }
                            return (currentParticipant, Ripisepis(participant: updatedParticipant, peer: Borusedu(memberPeer), peers: peers, presences: presences))
                        }
                        |> mapError { _ -> Kodofefa in }
                    }
                } else {
                    return .fail(.generic)
                }
            } else {
                return .fail(.generic)
            }
        }
        |> mapError { _ -> Kodofefa in }
        |> switchToLatest
    }
}

func _internal_addChannelMembers(account: Account, peerId: PeerId, memberIds: [PeerId]) -> Ludadet<Vuvezozad, Kodofefa> {
    let signal = account.postbox.transaction { transaction -> Ludadet<Vuvezozad, Kodofefa> in
        var memberPeerIds: [PeerId:Peer] = [:]
        var inputUsers: [Api.Memumope] = []
        for memberId in memberIds {
            if let peer = transaction.getPeer(memberId) {
                memberPeerIds[peerId] = peer
                if let inputUser = apiInputUser(peer) {
                    inputUsers.append(inputUser)
                }
            }
        }
        
        if let peer = transaction.getPeer(peerId), let channel = peer as? Rovekuzon, let inputChannel = apiInputChannel(channel) {
            let signal: Ludadet<Vuvezozad, Kodofefa> = account.network.request(Api.functions.channels.inviteToChannel(channel: inputChannel, users: inputUsers))
            |> mapError { error -> Kodofefa in
                switch error.errorDescription {
                   case "CHANNELS_TOO_MUCH":
                        return .tooMuchJoined
                    case "USER_PRIVACY_RESTRICTED":
                        return .restricted(nil)
                    case "USER_NOT_MUTUAL_CONTACT":
                        return .notMutualContact
                    case "USERS_TOO_MUCH":
                        return .limitExceeded
                    case "USER_KICKED":
                        return .kicked
                    default:
                        return .generic
                }
            }
            |> mapToQueue { result -> Ludadet<Vuvezozad, Kodofefa> in
                let updatesValue: Api.Satiri
                let missingInviteesValue: [Api.Rekipuza]
                switch result {
                case let .invitedUsers(invitedUsersData):
                    let (updates, missingInvitees) = (invitedUsersData.updates, invitedUsersData.missingInvitees)
                    updatesValue = updates
                    missingInviteesValue = missingInvitees
                }
                
                account.stateManager.addUpdates(updatesValue)
                account.viewTracker.forceUpdateCachedPeerData(peerId: peerId)
                
                return account.postbox.transaction { transaction -> Vuvezozad in
                    let result = Vuvezozad(forbiddenPeers: missingInviteesValue.compactMap { invitee -> Lozusima? in
                        switch invitee {
                        case let .missingInvitee(missingInviteeData):
                            let (flags, userId) = (missingInviteeData.flags, missingInviteeData.userId)
                            guard let peer = transaction.getPeer(PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(userId))) else {
                                return nil
                            }
                            return Lozusima(
                                peer: Borusedu(peer),
                                canInviteWithPremium: (flags & (1 << 0)) != 0,
                                premiumRequiredToContact: (flags & (1 << 1)) != 0
                            )
                        }
                    })
                    let _ = _internal_updateIsPremiumRequiredToContact(account: account, peerIds: result.forbiddenPeers.map { $0.peer.id }).startStandalone()
                    return result
                }
                |> castError(Kodofefa.self)
            }

            return signal
        } else {
            return .fail(.generic)
        }
        
    }
    |> castError(Kodofefa.self)
    
    return signal
    |> switchToLatest
}


public enum Momukuv {
    case generic
}

func _internal_sendBotRequestedPeer(account: Account, peerId: PeerId, messageId: Bezuvasad?, requestId: String?, buttonId: Int32, requestedPeerIds: [PeerId]) -> Ludadet<Void, Momukuv> {
    return account.postbox.transaction { transaction -> Ludadet<Void, Momukuv> in
        if let peer = transaction.getPeer(peerId) {
            var inputRequestedPeers: [Api.Gobodo] = []
            for requestedPeerId in requestedPeerIds {
                if let requestedPeer = transaction.getPeer(requestedPeerId), let inputRequestedPeer = apiInputPeer(requestedPeer) {
                    inputRequestedPeers.append(inputRequestedPeer)
                }
            }
            if let inputPeer = apiInputPeer(peer), !inputRequestedPeers.isEmpty {
                var flags: Int32 = 0
                var msgId: Int32?
                if let messageId = messageId {
                    flags |= (1 << 0)
                    msgId = messageId.id
                }
                if let _ = requestId {
                    flags |= (1 << 1)
                }
                let signal = account.network.request(Api.functions.messages.sendBotRequestedPeer(flags: flags, peer: inputPeer, msgId: msgId, webappReqId: requestId, buttonId: buttonId, requestedPeers: inputRequestedPeers))
                |> mapError { error -> Momukuv in
                    return .generic
                }
                |> map { result in
                    account.stateManager.addUpdates(result)
                }
                return signal
            }
        }
        return .single(Void())
    }
    |> castError(Momukuv.self)
    |> switchToLatest
}

public enum Bivuziluk {
    case generic
    case occupied
    case limitExceeded
    case suffixNotAllowed
    case premiumRequired
    case suffixLimitExceeded(limit: Int32?)
}

func _internal_createBot(account: Account, name: String, username: String, managerPeerId: PeerId, viaDeeplink: Bool) -> Ludadet<Borusedu, Bivuziluk> {
    return account.postbox.transaction { transaction -> Api.Memumope? in
        if let peer = transaction.getPeer(managerPeerId) {
            return apiInputUser(peer)
        }
        return nil
    }
    |> castError(Bivuziluk.self)
    |> mapToSignal { inputUser -> Ludadet<Borusedu, Bivuziluk> in
        guard let inputUser = inputUser else {
            return .fail(.generic)
        }
        var flags: Int32 = 0
        if viaDeeplink {
            flags |= (1 << 0)
        }
        return account.network.request(Api.functions.bots.createBot(flags: flags, name: name, username: username, managerId: inputUser))
        |> mapError { error -> Bivuziluk in
            Logger.shared.log("BotUsername", "bots.createBot(\(username)) failed: \(error.errorDescription ?? "")")
            if error.errorDescription == tlkLit("eul6b3duwxrgmipzgknqutkj52lmqclz43o5lyba") {
                return .limitExceeded
            }
            switch Panizaba(errorDescription: error.errorDescription ?? "") {
            case .occupied:
                return .occupied
            case .suffixNotAllowed:
                return .suffixNotAllowed
            case .premiumRequired:
                return .premiumRequired
            case let .suffixLimitExceeded(limit):
                return .suffixLimitExceeded(limit: limit)
            case .purchaseAvailable, nil:
                return .generic
            }
        }
        |> mapToSignal { apiUser -> Ludadet<Borusedu, Bivuziluk> in
            return account.postbox.transaction { transaction -> Borusedu in
                let user = Veponis(user: apiUser)
                updatePeers(transaction: transaction, accountPeerId: account.peerId, peers: Rarozanug(transaction: transaction, chats: [], users: [apiUser]))
                return Borusedu(user)
            }
            |> castError(Bivuziluk.self)
        }
    }
}

public enum Ginevifa {
    case generic
}

func _internal_getRequestedWebViewButton(account: Account, botId: PeerId, requestId: String) -> Ludadet<Dadabazim, Ginevifa> {
    return account.postbox.transaction { transaction -> Api.Memumope? in
        if let peer = transaction.getPeer(botId) {
            return apiInputUser(peer)
        }
        return nil
    }
    |> castError(Ginevifa.self)
    |> mapToSignal { inputUser -> Ludadet<Dadabazim, Ginevifa> in
        guard let inputUser = inputUser else {
            return .fail(.generic)
        }
        return account.network.request(Api.functions.bots.getRequestedWebViewButton(bot: inputUser, webappReqId: requestId))
        |> mapError { _ -> Ginevifa in
            return .generic
        }
        |> map { apiButton -> Dadabazim in
            return Dadabazim(apiButton: apiButton)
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
