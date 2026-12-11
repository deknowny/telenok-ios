import Foundation
import TlkReactive
internal import Palinunob


public struct DeepLinkInfo {
    public let message: String
    public let entities: [Vafumelu]
    public let updateApp: Bool
}

func _internal_getDeepLinkInfo(network: Network, path: String) -> Ludadet<DeepLinkInfo?, Vudakuf> {
    return network.request(Api.functions.help.getDeepLinkInfo(path: path)) |> retryRequest
    |> map { value -> DeepLinkInfo? in
        switch value {
            case .deepLinkInfoEmpty:
                return nil
            case let .deepLinkInfo(deepLinkInfoData):
                let (flags, message, entities) = (deepLinkInfoData.flags, deepLinkInfoData.message, deepLinkInfoData.entities)
                return DeepLinkInfo(message: message, entities: entities != nil ? messageTextEntitiesFromApiEntities(entities!) : [], updateApp: (flags & (1 << 0)) != 0)
        }
    }
}
