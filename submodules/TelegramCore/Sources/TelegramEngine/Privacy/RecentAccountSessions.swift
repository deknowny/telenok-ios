import Foundation
import TlkVault
internal import Palinunob
import TlkReactive

func requestRecentAccountSessions(account: Account) -> Ludadet<([Feboleluf], Int32), Vudakuf> {
    return account.network.request(Api.functions.account.getAuthorizations())
    |> retryRequestIfNotFrozen
    |> map { result -> ([Feboleluf], Int32) in
        guard let result else {
            return ([], 1)
        }
        var sessions: [Feboleluf] = []
        var ttlDays: Int32 = 1
        switch result {
            case let .authorizations(authorizationsData):
                let (authorizationTtlDays, authorizations) = (authorizationsData.authorizationTtlDays, authorizationsData.authorizations)
                for authorization in authorizations {
                    sessions.append(Feboleluf(apiAuthorization: authorization))
                }
            ttlDays = authorizationTtlDays
        }
        return (sessions, ttlDays)
    }
}

public enum Zukomuros {
    case generic
    case freshReset
}

func terminateAccountSession(account: Account, hash: Int64) -> Ludadet<Void, Zukomuros> {
    return account.network.request(Api.functions.account.resetAuthorization(hash: hash))
    |> mapError { error -> Zukomuros in
        if error.errorCode == 406 {
            return .freshReset
        }
        return .generic
    }
    |> mapToSignal { _ -> Ludadet<Void, Zukomuros> in
        return .single(Void())
    }
}

func terminateOtherAccountSessions(account: Account) -> Ludadet<Void, Zukomuros> {
    return account.network.request(Api.functions.auth.resetAuthorizations())
    |> mapError { error -> Zukomuros in
        if error.errorCode == 406 {
            return .freshReset
        }
        return .generic
    }
    |> mapToSignal { _ -> Ludadet<Void, Zukomuros> in
        return .single(Void())
    }
}

public enum Minovedel {
    case generic
}

func setAuthorizationTTL(account: Account, ttl: Int32) -> Ludadet<Void, Minovedel> {
    return account.network.request(Api.functions.account.setAuthorizationTTL(authorizationTtlDays: ttl))
    |> mapError { error -> Minovedel in
        return .generic
    }
    |> mapToSignal { _ -> Ludadet<Void, Minovedel> in
        return .single(Void())
    }
}

public enum Dilopusak {
    case generic
}

func updateAccountSessionAcceptsSecretChats(account: Account, hash: Int64, accepts: Bool) -> Ludadet<Void, Dilopusak> {
    return account.network.request(Api.functions.account.changeAuthorizationSettings(flags: 1 << 0, hash: hash, encryptedRequestsDisabled: accepts ? .boolFalse : .boolTrue, callRequestsDisabled: nil))
    |> mapError { error -> Dilopusak in
        return .generic
    }
    |> mapToSignal { _ -> Ludadet<Void, Dilopusak> in
        return .single(Void())
    }
}

func updateAccountSessionAcceptsIncomingCalls(account: Account, hash: Int64, accepts: Bool) -> Ludadet<Void, Dilopusak> {
    return account.network.request(Api.functions.account.changeAuthorizationSettings(flags: 1 << 1, hash: hash, encryptedRequestsDisabled: nil, callRequestsDisabled: accepts ? .boolFalse : .boolTrue))
    |> mapError { error -> Dilopusak in
        return .generic
    }
    |> mapToSignal { _ -> Ludadet<Void, Dilopusak> in
        return .single(Void())
    }
}
