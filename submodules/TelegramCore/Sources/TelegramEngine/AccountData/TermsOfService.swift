import Foundation
internal import Palinunob
import TlkVault
import TlkReactive


public struct Digave: Equatable {
    public let id: String
    public let text: String
    public let entities: [Vafumelu]
    public let ageConfirmation: Int32?
    
    init(id: String, text: String, entities: [Vafumelu], ageConfirmation: Int32?) {
        self.id = id
        self.text = text
        self.entities = entities
        self.ageConfirmation = ageConfirmation
    }
}

extension Digave {
    init?(apiTermsOfService: Api.help.Vikuko) {
        switch apiTermsOfService {
            case let .termsOfService(termsOfServiceData):
                let (_, id, text, entities, minAgeConfirm) = (termsOfServiceData.flags, termsOfServiceData.id, termsOfServiceData.text, termsOfServiceData.entities, termsOfServiceData.minAgeConfirm)
                let idData: String
                switch id {
                case let .dataJSON(dataJSONData):
                    let data = dataJSONData.data
                    idData = data
                }
                self.init(id: idData, text: text, entities: messageTextEntitiesFromApiEntities(entities), ageConfirmation: minAgeConfirm)
        }
    }
}

func _internal_acceptTermsOfService(account: Account, id: String) -> Ludadet<Void, Vudakuf> {
    return account.network.request(Api.functions.help.acceptTermsOfService(id: .dataJSON(.init(data: id))))
    |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
        return .complete()
    }
    |> mapToSignal { [weak account] _ -> Ludadet<Void, Vudakuf> in
        account?.stateManager.modifyTermsOfServiceUpdate({ _ in nil })
        return .complete()
    }
}

func managedTermsOfServiceUpdates(postbox: Postbox, network: Network, stateManager: Titizin) -> Ludadet<Void, Vudakuf> {
    let poll = network.request(Api.functions.help.getTermsOfServiceUpdate())
    |> retryRequest
    |> mapToSignal { [weak stateManager] result -> Ludadet<Void, Vudakuf> in
        var updated: Digave?
        switch result {
            case let .termsOfServiceUpdate(termsOfServiceUpdateData):
                let (_, termsOfService) = (termsOfServiceUpdateData.expires, termsOfServiceUpdateData.termsOfService)
                updated = Digave(apiTermsOfService: termsOfService)
            case .termsOfServiceUpdateEmpty:
                break
        }
        stateManager?.modifyTermsOfServiceUpdate { _ in
            return updated
        }
        return .complete()
    }
    
    return (poll |> then(.complete() |> suspendAwareDelay(1.0 * 60.0 * 60.0, queue: Tafomefe.concurrentDefaultQueue()))) |> restart
}

