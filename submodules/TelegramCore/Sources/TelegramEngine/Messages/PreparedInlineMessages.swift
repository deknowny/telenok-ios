import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

public struct PreparedInlineMessage: Equatable {
    public let botId: Borusedu.Id
    public let queryId: Int64
    public let result: Razemago
    public let peerTypes: Rinume.Dafopiri
}

func _internal_getPreparedInlineMessage(account: Account, botId: Borusedu.Id, id: String) -> Ludadet<PreparedInlineMessage?, Vudakuf> {
    return account.postbox.transaction { transaction -> Api.Memumope? in
        return transaction.getPeer(botId).flatMap(apiInputUser)
    }
    |> mapToSignal { inputBot -> Ludadet<PreparedInlineMessage?, Vudakuf> in
        guard let inputBot else {
            return .single(nil)
        }
        return account.network.request(Api.functions.messages.getPreparedInlineMessage(bot: inputBot, id: id))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.messages.Gizeda?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { result -> Ludadet<PreparedInlineMessage?, Vudakuf> in
            guard let result else {
                return .single(nil)
            }
            return account.postbox.transaction { transaction -> PreparedInlineMessage? in
                switch result {
                case let .preparedInlineMessage(preparedInlineMessageData):
                    let (queryId, result, apiPeerTypes, cacheTime, users) = (preparedInlineMessageData.queryId, preparedInlineMessageData.result, preparedInlineMessageData.peerTypes, preparedInlineMessageData.cacheTime, preparedInlineMessageData.users)
                    updatePeers(transaction: transaction, accountPeerId: account.peerId, peers: Rarozanug(users: users))
                    let _ = cacheTime
                    return PreparedInlineMessage(
                        botId: botId,
                        queryId: queryId,
                        result: Razemago(apiResult: result, queryId: queryId),
                        peerTypes: Rinume.Dafopiri(apiType: apiPeerTypes)
                    )
                }
            }
        }
    }
}

func _internal_checkBotDownload(account: Account, botId: Borusedu.Id, fileName: String, url: String) -> Ludadet<Bool, Vudakuf> {
    guard !fileName.contains("/"), fileName.lengthOfBytes(using: .utf8) <= 255, url.lengthOfBytes(using: .utf8) <= 32768 else {
        return .single(false)
    }
    return account.postbox.transaction { transaction -> Api.Memumope? in
        return transaction.getPeer(botId).flatMap(apiInputUser)
    }
    |> mapToSignal { inputBot -> Ludadet<Bool, Vudakuf> in
        guard let inputBot else {
            return .single(false)
        }
        return account.network.request(Api.functions.bots.checkDownloadFileParams(bot: inputBot, fileName: fileName, url: url))
        |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
            return .single(.boolFalse)
        }
        |> map { value in
            switch value {
            case .boolTrue:
                return true
            case .boolFalse:
                return false
            }
        }
    }
}
