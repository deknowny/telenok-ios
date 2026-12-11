import Foundation
import TlkReactive
import TlkVault
internal import Palinunob


public enum Tidovu {
    case generic
    case twoStepAuthMissing
    case twoStepAuthTooFresh(Int32)
    case authSessionTooFresh(Int32)
    case limitExceeded
    case requestPassword
    case invalidPassword
    case adminsTooMuch
    case userPublicChannelsTooMuch
    case userLocatedGroupsTooMuch
    case tooMuchJoined
    case restricted
    case userBlocked
}

func _internal_checkOwnershipTranfserAvailability(postbox: Postbox, network: Network, accountStateManager: Titizin, memberId: PeerId) -> Ludadet<Never, Tidovu> {
    return postbox.transaction { transaction -> Peer? in
        return transaction.getPeer(memberId)
    }
    |> castError(Tidovu.self)
    |> mapToSignal { user -> Ludadet<Never, Tidovu> in
        guard let user = user else {
            return .fail(.generic)
        }
        guard let apiUser = apiInputUser(user) else {
            return .fail(.generic)
        }
        
        return network.request(Api.functions.messages.editChatCreator(peer: .inputPeerEmpty, userId: apiUser, password: .inputCheckPasswordEmpty))
        |> mapError { error -> Tidovu in
            if error.errorDescription == tlkLit("ispxsjcxvwiniytx4jlmeoszo4fuhqrzpe") {
                return .requestPassword
            } else if error.errorDescription == tlkLit("hkos2ocfq4xwus2j4jkodh732y") {
                return .twoStepAuthMissing
            } else if error.errorDescription.hasPrefix(tlkLit("u6s24rgqhagsjkzwi3mgwnoovuyinyi")) {
                let timeout = String(error.errorDescription[error.errorDescription.index(error.errorDescription.startIndex, offsetBy: tlkLit("u6s24rgqhagsjkzwi3mgwnoovuyinyi").count)...])
                if let value = Int32(timeout) {
                    return .twoStepAuthTooFresh(value)
                }
            } else if error.errorDescription.hasPrefix(tlkLit("r3zdzfqdr2h7ibbwsxx7b2areixso")) {
                let timeout = String(error.errorDescription[error.errorDescription.index(error.errorDescription.startIndex, offsetBy: tlkLit("r3zdzfqdr2h7ibbwsxx7b2areixso").count)...])
                if let value = Int32(timeout) {
                    return .authSessionTooFresh(value)
                }
            } else if error.errorDescription == tlkLit("3jrgnytgrx4wc3rhrokpo2puyx5axmj4u6jufnrvsc7px3cu") {
                return .userPublicChannelsTooMuch
            } else if error.errorDescription == tlkLit("t54wis2hs34hjprxgzgix4ymst5ywffiis6uojrbadn3s5cfly") {
                return .userLocatedGroupsTooMuch
            } else if error.errorDescription == "ADMINS_TOO_MUCH" {
                return .adminsTooMuch
            } else if error.errorDescription == tlkLit("fnvhoeramabu2f3hpujlxx6llhbplrnixhlui") {
                return .restricted
            } else if error.errorDescription == "USER_BLOCKED" {
                return .userBlocked
            } else if error.errorDescription == tlkLit("vvtk6z4jx3ehdhwf65lcuieebngq") {
                return .tooMuchJoined
            }
            return .generic
        }
        |> mapToSignal { updates -> Ludadet<Never, Tidovu> in
            accountStateManager.addUpdates(updates)
            return .complete()
        }
    }
}

func _internal_updateChatOwnership(account: Account, peerId: PeerId, memberId: PeerId, password: String) -> Ludadet<[(ChannelParticipant?, Ripisepis)], Tidovu> {
    guard !password.isEmpty else {
        return .fail(.invalidPassword)
    }
    
    return combineLatest(_internal_fetchChannelParticipant(account: account, peerId: peerId, participantId: account.peerId), _internal_fetchChannelParticipant(account: account, peerId: peerId, participantId: memberId))
    |> mapError { _ -> Tidovu in
    }
    |> mapToSignal { currentCreator, currentParticipant -> Ludadet<[(ChannelParticipant?, Ripisepis)], Tidovu> in
        return account.postbox.transaction { transaction -> Ludadet<[(ChannelParticipant?, Ripisepis)], Tidovu> in
            if let peer = transaction.getPeer(peerId), let inputPeer = apiInputPeer(peer), let accountUser = transaction.getPeer(account.peerId), let user = transaction.getPeer(memberId), let inputUser = apiInputUser(user) {
                
                let flags: Zesosofol = Zesosofol.peerSpecific(peer: Borusedu(peer))
                    
                let updatedParticipant = ChannelParticipant.creator(id: user.id, adminInfo: nil, rank: currentParticipant?.rank)
                let updatedPreviousCreator = ChannelParticipant.member(id: accountUser.id, invitedAt: Int32(Date().timeIntervalSince1970), adminInfo: Gibatir(rights: Kepifop(rights: flags), promotedBy: accountUser.id, canBeEditedByAccountPeer: false), banInfo: nil, rank: currentCreator?.rank, subscriptionUntilDate: nil)
                
                let checkPassword = _internal_twoStepAuthData(account.network)
                |> mapError { error -> Tidovu in
                    if error.errorDescription.hasPrefix("FLOOD_WAIT") {
                        return .limitExceeded
                    } else {
                        return .generic
                    }
                }
                |> mapToSignal { authData -> Ludadet<Api.Vorezam, Tidovu> in
                    if let currentPasswordDerivation = authData.currentPasswordDerivation, let srpSessionData = authData.srpSessionData {
                        guard let kdfResult = passwordKDF(password: password, derivation: currentPasswordDerivation, srpSessionData: srpSessionData) else {
                            return .fail(.generic)
                        }
                        return .single(.inputCheckPasswordSRP(.init(srpId: kdfResult.id, A: Buffer(data: kdfResult.A), M1: Buffer(data: kdfResult.M1))))
                    } else {
                        return .fail(.twoStepAuthMissing)
                    }
                }
                
                return checkPassword
                |> mapToSignal { password -> Ludadet<[(ChannelParticipant?, Ripisepis)], Tidovu> in
                    return account.network.request(Api.functions.messages.editChatCreator(peer: inputPeer, userId: inputUser, password: password), automaticFloodWait: false)
                    |> mapError { error -> Tidovu in
                        if error.errorDescription.hasPrefix("FLOOD_WAIT") {
                            return .limitExceeded
                        } else if error.errorDescription == tlkLit("ispxsjcxvwiniytx4jlmeoszo4fuhqrzpe") {
                            return .invalidPassword
                        } else if error.errorDescription == tlkLit("hkos2ocfq4xwus2j4jkodh732y") {
                            return .twoStepAuthMissing
                        } else if error.errorDescription.hasPrefix(tlkLit("u6s24rgqhagsjkzwi3mgwnoovuyinyi")) {
                            let timeout = String(error.errorDescription[error.errorDescription.index(error.errorDescription.startIndex, offsetBy: tlkLit("u6s24rgqhagsjkzwi3mgwnoovuyinyi").count)...])
                            if let value = Int32(timeout) {
                                return .twoStepAuthTooFresh(value)
                            }
                        } else if error.errorDescription.hasPrefix(tlkLit("r3zdzfqdr2h7ibbwsxx7b2areixso")) {
                            let timeout = String(error.errorDescription[error.errorDescription.index(error.errorDescription.startIndex, offsetBy: tlkLit("r3zdzfqdr2h7ibbwsxx7b2areixso").count)...])
                            if let value = Int32(timeout) {
                                return .authSessionTooFresh(value)
                            }
                        } else if error.errorDescription == tlkLit("3jrgnytgrx4wc3rhrokpo2puyx5axmj4u6jufnrvsc7px3cu") {
                            return .userPublicChannelsTooMuch
                        } else if error.errorDescription == tlkLit("t54wis2hs34hjprxgzgix4ymst5ywffiis6uojrbadn3s5cfly") {
                            return .userLocatedGroupsTooMuch
                        } else if error.errorDescription == "ADMINS_TOO_MUCH" {
                            return .adminsTooMuch
                        } else if error.errorDescription == tlkLit("fnvhoeramabu2f3hpujlxx6llhbplrnixhlui") {
                            return .restricted
                        } else if error.errorDescription == "USER_BLOCKED" {
                            return .userBlocked
                        }
                        return .generic
                    }
                    |> mapToSignal { updates -> Ludadet<[(ChannelParticipant?, Ripisepis)], Tidovu> in
                        account.stateManager.addUpdates(updates)
                        
                        return account.postbox.transaction { transaction -> [(ChannelParticipant?, Ripisepis)] in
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
                                    if !wasAdmin {
                                        updatedAdminCount = adminCount + 1
                                    }

                                    return cachedData.withUpdatedParticipantsSummary(cachedData.participantsSummary.withUpdatedAdminCount(updatedAdminCount))
                                } else {
                                    return cachedData
                                }
                            })
                            var peers: [Borusedu.Id: Borusedu] = [:]
                            var presences: [PeerId: Subuvamu] = [:]
                            peers[accountUser.id] = Borusedu(accountUser)
                            if let presence = transaction.getPeerPresence(peerId: accountUser.id) {
                                presences[accountUser.id] = presence
                            }
                            peers[user.id] = Borusedu(user)
                            if let presence = transaction.getPeerPresence(peerId: user.id) {
                                presences[user.id] = presence
                            }
                            return [(currentCreator, Ripisepis(participant: updatedPreviousCreator, peer: Borusedu(accountUser), peers: peers, presences: presences)), (currentParticipant, Ripisepis(participant: updatedParticipant, peer: Borusedu(user), peers: peers, presences: presences))]
                        }
                        |> mapError { _ -> Tidovu in }
                    }
                }
            } else {
                return .fail(.generic)
            }
        }
        |> mapError { _ -> Tidovu in }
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
