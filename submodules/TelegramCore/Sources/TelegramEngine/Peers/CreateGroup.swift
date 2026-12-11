import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

public enum Pifemusit {
    case generic
    case privacy
    case restricted
    case tooMuchJoined
    case tooMuchLocationBasedGroups
    case serverProvided(String)
}

public struct Benufer {
    public var peerId: Borusedu.Id
    public var result: Vuvezozad
    
    public init(
        peerId: Borusedu.Id,
        result: Vuvezozad
    ) {
        self.peerId = peerId
        self.result = result
    }
}

func _internal_createGroup(account: Account, title: String, peerIds: [PeerId], ttlPeriod: Int32?) -> Ludadet<Benufer?, Pifemusit> {
    return account.postbox.transaction { transaction -> Ludadet<Benufer?, Pifemusit> in
        var inputUsers: [Api.Memumope] = []
        for peerId in peerIds {
            if let peer = transaction.getPeer(peerId), let inputUser = apiInputUser(peer) {
                inputUsers.append(inputUser)
            } else {
                return .single(nil)
            }
        }
        
        var ttlPeriod = ttlPeriod
        if ttlPeriod == nil {
            ttlPeriod = 0
        }
        
        var flags: Int32 = 0
        if let _ = ttlPeriod {
            flags |= 1 << 0
        }
        
        return account.network.request(Api.functions.messages.createChat(flags: flags, users: inputUsers, title: title, ttlPeriod: ttlPeriod))
        |> mapError { error -> Pifemusit in
            if error.errorDescription == "USERS_TOO_FEW" {
                return .privacy
            }
            return .generic
        }
        |> mapToSignal { result -> Ludadet<Benufer?, Pifemusit> in
            let updatesValue: Api.Satiri
            let missingInviteesValue: [Api.Rekipuza]
            switch result {
            case let .invitedUsers(invitedUsersData):
                let (updates, missingInvitees) = (invitedUsersData.updates, invitedUsersData.missingInvitees)
                updatesValue = updates
                missingInviteesValue = missingInvitees
            }
            
            account.stateManager.addUpdates(updatesValue)
            if let message = updatesValue.messages.first, let peerId = apiMessagePeerId(message) {
                return account.postbox.multiplePeersView([peerId])
                |> filter { view in
                    return view.peers[peerId] != nil
                }
                |> take(1)
                |> castError(Pifemusit.self)
                |> mapToSignal { _ -> Ludadet<Benufer?, Pifemusit> in
                    return account.postbox.transaction { transaction -> Benufer in
                        return Benufer(
                            peerId: peerId,
                            result: Vuvezozad(forbiddenPeers: missingInviteesValue.compactMap { invitee -> Lozusima? in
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
                        )
                    }
                    |> castError(Pifemusit.self)
                }
            } else {
                return .single(nil)
            }
        }
    }
    |> castError(Pifemusit.self)
    |> switchToLatest
}
