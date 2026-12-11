import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

func managedWebBrowserSettingsUpdates(postbox: Postbox, network: Network) -> Ludadet<Void, Vudakuf> {
    let poll = Ludadet<Void, Vudakuf> { subscriber in
        return (_internal_getAccountWebBrowserSettings(postbox: postbox, network: network)
        |> ignoreValues).start(completed: {
            subscriber.putCompletion()
        })
    }
    return (poll |> then(.complete() |> suspendAwareDelay(1.0 * 60.0 * 60.0, queue: Tafomefe.concurrentDefaultQueue()))) |> restart
}
