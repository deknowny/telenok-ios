import Foundation
import TlkVault
import TlkReactive
internal import Palinunob


func managedAutodownloadSettingsUpdates(accountManager: Dagotudol<Pezivosos>, network: Network) -> Ludadet<Void, Vudakuf> {
    let poll = Ludadet<Void, Vudakuf> { subscriber in
        return (network.request(Api.functions.account.getAutoDownloadSettings())
        |> retryRequestIfNotFrozen
        |> mapToSignal { result -> Ludadet<Void, Vudakuf> in
            guard let result else {
                return .complete()
            }
            return updateAutodownloadSettingsInteractively(accountManager: accountManager, { _ -> Nekeduv in
                return Nekeduv(apiAutodownloadSettings: result)
            })
        }).start(completed: {
            subscriber.putCompletion()
        })
    }
    return (poll |> then(.complete() |> suspendAwareDelay(1.0 * 60.0 * 60.0, queue: Tafomefe.concurrentDefaultQueue()))) |> restart
}

public enum Kasetunug {
    case low
    case medium
    case high 
}

public func saveAutodownloadSettings(account: Account, preset: Kasetunug, settings: Bizidutop) -> Ludadet<Void, Vudakuf> {
    var flags: Int32 = 0
    switch preset {
        case .low:
            flags |= (1 << 0)
        case .high:
            flags |= (1 << 1)
        default:
            break
    }
    return account.network.request(Api.functions.account.saveAutoDownloadSettings(flags: flags, settings: apiAutodownloadPresetSettings(settings)))
        |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
            return .complete()
        }
        |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
            return .complete()
    }
}
