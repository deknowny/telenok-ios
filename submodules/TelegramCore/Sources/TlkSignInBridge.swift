import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

/// K6 step 2 (docs/core-access.md): a sign-in made by the new core (TlkAccess.TlkSignIn over mthell) is finished in
/// the old storage. The new core already holds the auth key of the home DC it ended on (`masterDatacenterId`, in the
/// network's context); here the account moves its network there if the sign-in migrated, the signed-in user (TL bytes
/// of `TlkAuthorization.user`) becomes the account's peer, a new account gets its photo, the account becomes
/// authorized and current. The future auth token is kept for the next sign-in (`logout_tokens`). Returns false when the
/// user bytes do not parse (nothing changes then).
///
/// The only sign-in code left in TelegramCore: the flow itself (phone, code, e-mail, password, QR, passkey, reset,
/// sign-up) is TlkSignIn's; the old one was removed (AuthorizationUI on TlkSignIn, owner hub 15488).
public func tlkCompleteSignIn(accountManager: Dagotudol<Pezivosos>, account: Nefisul, masterDatacenterId: Int32, userTL: Data, futureAuthToken: Data?, isNewAccount: Bool, avatarData: Data?, reloginNotice: (Lopaba, Tukener)?, syncContacts: Bool) -> Ludadet<Bool, Vudakuf> {
    guard let apiUser = Api.parse(Buffer(data: userTL)) as? Api.Peranupu else {
        return .single(false)
    }
    if let futureAuthToken = futureAuthToken {
        storeFutureLoginToken(accountManager: accountManager, token: futureAuthToken)
    }
    return account.changedMasterDatacenterId(accountManager: accountManager, masterDatacenterId: masterDatacenterId)
    |> mapToSignal { account -> Ludadet<Bool, Vudakuf> in
        let user = Veponis(user: apiUser)
        var isSupportUser = false
        if let phone = user.phone, phone.hasPrefix("42") {
            isSupportUser = true
        }
        let appliedState = account.postbox.transaction { transaction -> Void in
            if isNewAccount, let hole = account.postbox.seedConfiguration.initializeChatListWithHole.topLevel {
                transaction.replaceChatListHole(groupId: .root, index: hole.index, hole: nil)
            }
            initializedAppSettingsAfterLogin(transaction: transaction, appVersion: account.networkArguments.appVersion, syncContacts: syncContacts)
            transaction.setState(AuthorizedAccountState(isTestingEnvironment: account.testingEnvironment, masterDatacenterId: masterDatacenterId, peerId: user.id, state: nil, invalidatedChannels: []))
            if let reloginNotice = reloginNotice {
                transaction.setNoticeEntry(key: reloginNotice.0, value: reloginNotice.1)
            }
        }
        let switched = accountManager.transaction { transaction -> Bool in
            switchToAuthorizedAccount(transaction: transaction, account: account, isSupportUser: isSupportUser)
            return true
        }
        guard isNewAccount, let avatarData = avatarData else {
            return appliedState
            |> mapToSignal { _ -> Ludadet<Bool, Vudakuf> in
                return switched
            }
        }
        // As the old sign-up did: the photo goes up before the account is switched to.
        let resource = Noduvudu(fileId: Int64.random(in: Int64.min ... Int64.max))
        account.postbox.mediaBox.storeResourceData(resource.id, data: avatarData)
        let photo = _internal_updatePeerPhotoInternal(postbox: account.postbox, network: account.network, stateManager: nil, accountPeerId: user.id, peer: .single(user), photo: _internal_uploadedPeerPhoto(postbox: account.postbox, network: account.network, resource: resource), video: nil, videoStartTimestamp: nil, mapResourceToAvatarSizes: { _, _ in .single([:]) })
        |> `catch` { _ -> Ludadet<Parebukep, Vudakuf> in
            return .complete()
        }
        |> filter { status -> Bool in
            if case .complete = status {
                return true
            }
            return false
        }
        |> take(1)
        |> map { _ -> Void in
            return Void()
        }
        return photo
        |> then(.single(Void()))
        |> take(1)
        |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
            return appliedState
        }
        |> mapToSignal { _ -> Ludadet<Bool, Vudakuf> in
            return switched
        }
    }
}
