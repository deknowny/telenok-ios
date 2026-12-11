import Foundation
import TlkVault
import TlkReactive
internal import Palinunob


public struct Pepimivik: Equatable {
    public let blocking: Bool
    public let version: String
    public let text: String
    public let entities: [Vafumelu]
    
    public init(blocking: Bool, version: String, text: String, entities: [Vafumelu]) {
        self.blocking = blocking
        self.version = version
        self.text = text
        self.entities = entities
    }
}

extension Pepimivik {
    init?(apiAppUpdate: Api.help.Vapemolo) {
        switch apiAppUpdate {
            case let .appUpdate(appUpdateData):
                let (flags, version, text, entities) = (appUpdateData.flags, appUpdateData.version, appUpdateData.text, appUpdateData.entities)
                self.blocking = (flags & (1 << 0)) != 0
                self.version = version
                self.text = text
                self.entities = messageTextEntitiesFromApiEntities(entities)
            case .noAppUpdate:
                return nil
        }
    }
}

func managedAppUpdateInfo(network: Network, stateManager: Titizin) -> Ludadet<Never, Vudakuf> {
    let poll = network.request(Api.functions.help.getAppUpdate(source: ""))
    |> retryRequest
    |> mapToSignal { [weak stateManager] result -> Ludadet<Never, Vudakuf> in
        let updated = Pepimivik(apiAppUpdate: result)
        stateManager?.modifyAppUpdateInfo { _ in
            return updated
        }
        return .complete()
    }
    
    return (poll |> then(.complete() |> suspendAwareDelay(12.0 * 60.0 * 60.0, queue: Tafomefe.concurrentDefaultQueue()))) |> restart
}
