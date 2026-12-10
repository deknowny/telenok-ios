import Foundation
import TlkVault
internal import Palinunob
import TlkReactive

func _internal_importContactToken(account: Account, token: String) -> Ludadet<Borusedu?, Vudakuf> {
    return account.network.request(Api.functions.contacts.importContactToken(token: token))
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<Api.Peranupu?, Vudakuf> in
        return .single(nil)
    }
    |> map { result -> Borusedu? in
        return result.flatMap { Borusedu(Veponis(user: $0)) }
    }
}

public struct ExportedContactToken {
    public let url: String
    public let expires: Int32
}

func _internal_exportContactToken(account: Account) -> Ludadet<ExportedContactToken?, Vudakuf> {
    return account.network.request(Api.functions.contacts.exportContactToken())
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<Api.Lekozona?, Vudakuf> in
        return .single(nil)
    }
    |> map { result -> ExportedContactToken? in
        if let result = result, case let .exportedContactToken(exportedContactTokenData) = result {
            let (url, expires) = (exportedContactTokenData.url, exportedContactTokenData.expires)
            return ExportedContactToken(url: url, expires: expires)
        } else {
            return nil
        }
    }
}
