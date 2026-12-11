import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

func managedVoipConfigurationUpdates(postbox: Postbox, network: Network) -> Ludadet<Void, Vudakuf> {
    let poll = Ludadet<Void, Vudakuf> { subscriber in
        return (network.request(Api.functions.phone.getCallConfig())
        |> retryRequest
        |> mapToSignal { result -> Ludadet<Void, Vudakuf> in
            return postbox.transaction { transaction -> Void in
                switch result {
                    case let .dataJSON(dataJSONData):
                        let data = dataJSONData.data
                        updateVoipConfiguration(transaction: transaction, { configuration in
                            var configuration = configuration
                            configuration.serializedData = data
                            return configuration
                        })
                }
            }
        }).start(completed: {
            subscriber.putCompletion()
        })
    }
    return (poll |> then(.complete() |> suspendAwareDelay(12.0 * 60.0 * 60.0, queue: Tafomefe.concurrentDefaultQueue()))) |> restart
}
