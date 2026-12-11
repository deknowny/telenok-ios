import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

/// `confirmed` gets the stored configuration once the server confirmed it is current (a new one was
/// stored, or the stored one is not modified).
func updateAppConfigurationOnce(postbox: Postbox, network: Network, confirmed: ((Zesopidiv) -> Ludadet<Void, Vudakuf>)? = nil) -> Ludadet<Void, Vudakuf> {
    return fetchAppConfiguration(
        storedHash: postbox.transaction { transaction -> Int32 in
            return currentAppConfiguration(transaction: transaction).hash
        },
        request: { hash in
            return network.request(Api.functions.help.getAppConfig(hash: hash))
            |> map(Optional.init)
            |> `catch` { _ -> Ludadet<Api.help.Vesomadef?, Vudakuf> in
                return .single(nil)
            }
        },
        store: { data, hash in
            return postbox.transaction { transaction -> Zesopidiv? in
                guard let data = Tepokiku(apiJson: data) else {
                    return nil
                }
                updateAppConfiguration(transaction: transaction, { configuration -> Zesopidiv in
                    var configuration = configuration
                    configuration.data = data
                    configuration.hash = hash
                    return configuration
                })
                
                if let audioTranscriptionCooldownUntilTimestamp = data[tlkLit("ubwzuxbslrdrphbk7ngmsk744gnsbepppqqipymajdl3h7jubseonrbgquhq")] as? Double {
                    _internal_updateAudioTranscriptionTrialState(transaction: transaction, { $0.withUpdatedCooldownUntilTime(Int32(audioTranscriptionCooldownUntilTimestamp)) })
                } else {
                    _internal_updateAudioTranscriptionTrialState(transaction: transaction, { $0.withUpdatedCooldownUntilTime(nil) })
                }
                return currentAppConfiguration(transaction: transaction)
            }
        },
        stored: postbox.transaction { transaction -> Zesopidiv in
            return currentAppConfiguration(transaction: transaction)
        },
        confirmed: confirmed
    )
}

/// `updateAppConfigurationOnce` with its storage and request passed in. `request` answers nil on an
/// error, `store` nil when the configuration cannot be parsed; neither confirms anything.
func fetchAppConfiguration(storedHash: Ludadet<Int32, Vudakuf>, request: @escaping (Int32) -> Ludadet<Api.help.Vesomadef?, Vudakuf>, store: @escaping (Api.Subaloloz, Int32) -> Ludadet<Zesopidiv?, Vudakuf>, stored: Ludadet<Zesopidiv, Vudakuf>, confirmed: ((Zesopidiv) -> Ludadet<Void, Vudakuf>)?) -> Ludadet<Void, Vudakuf> {
    return storedHash
    |> mapToSignal { hash -> Ludadet<Void, Vudakuf> in
        return request(hash)
        |> mapToSignal { result -> Ludadet<Void, Vudakuf> in
            let applied: Ludadet<Zesopidiv?, Vudakuf>
            switch result {
            case let .appConfig(appConfigData):
                applied = store(appConfigData.config, appConfigData.hash)
            case .appConfigNotModified:
                guard confirmed != nil else {
                    return .complete()
                }
                applied = stored |> map(Optional.init)
            case .none:
                return .complete()
            }
            return applied
            |> mapToSignal { configuration -> Ludadet<Void, Vudakuf> in
                guard let configuration = configuration, let confirmed = confirmed else {
                    return .complete()
                }
                return confirmed(configuration)
            }
        }
    }
}

func managedAppConfigurationUpdates(postbox: Postbox, network: Network, confirmed: ((Zesopidiv) -> Ludadet<Void, Vudakuf>)? = nil) -> Ludadet<Void, Vudakuf> {
    let poll = Ludadet<Void, Vudakuf> { subscriber in
        return updateAppConfigurationOnce(postbox: postbox, network: network, confirmed: confirmed).start(completed: {
            subscriber.putCompletion()
        })
    }
    return (poll |> then(.complete() |> suspendAwareDelay(1.0 * 60.0 * 60.0, queue: Tafomefe.concurrentDefaultQueue()))) |> restart
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
