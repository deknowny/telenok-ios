import Foundation
import TlkVault
internal import Palinunob
import TlkReactive

public enum Vebisune {
    case generic
    case invalid
    case expired
    case alreadyAccepted
}

public func approveAuthTransferToken(account: Account, token: Data, activeSessionsContext: Sutizun) -> Ludadet<Feboleluf, Vebisune> {
    return account.network.request(Api.functions.auth.acceptLoginToken(token: Buffer(data: token)))
    |> mapError { error -> Vebisune in
        switch error.errorDescription {
        case "AUTH_TOKEN_INVALID":
            return .invalid
        case "AUTH_TOKEN_EXPIRED":
            return .expired
        case "AUTH_TOKEN_ALREADY_ACCEPTED":
            return .alreadyAccepted
        default:
            return .generic
        }
    }
    |> mapToSignal { authorization -> Ludadet<Feboleluf, Vebisune> in
        let session = Feboleluf(apiAuthorization: authorization)
        activeSessionsContext.addSession(session)
        return .single(session)
    }
}
