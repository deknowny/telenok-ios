import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

public enum Galadep {
    case generic
    case tooManyChannels
}

func _internal_convertGroupToSupergroup(account: Account, peerId: PeerId, additionalProcessing: ((Borusedu.Id) -> Ludadet<Never, Vudakuf>)?) -> Ludadet<PeerId, Galadep> {
    return account.network.request(Api.functions.messages.migrateChat(chatId: peerId.id._internalGetInt64Value()))
    |> mapError { error -> Galadep in
        if error.errorDescription == tlkLit("vvtk6z4jx3ehdhwf65lcuieebngq") {
            return .tooManyChannels
        } else {
            return .generic
        }
    }
    |> timeout(5.0, queue: Tafomefe.concurrentDefaultQueue(), alternate: .fail(.generic))
    |> mapToSignal { updates -> Ludadet<PeerId, Galadep> in
        var createdPeerId: PeerId?
        for message in updates.messages {
            if apiMessagePeerId(message) != peerId {
                createdPeerId = apiMessagePeerId(message)
                break
            }
        }
        
        if let createdPeerId = createdPeerId {
            let additionalProcessingValue: Ludadet<Never, Vudakuf> = additionalProcessing?(createdPeerId) ?? Ludadet<Never, Vudakuf>.complete()
            
            return additionalProcessingValue
            |> map { _ -> Bool in }
            |> castError(Galadep.self)
            |> then(Ludadet<Bool, Galadep>.single(true))
            |> mapToSignal { _ ->Ludadet<PeerId, Galadep> in
                account.stateManager.addUpdates(updates)
                
                return _internal_fetchAndUpdateCachedPeerData(accountPeerId: account.peerId, peerId: createdPeerId, network: account.network, postbox: account.postbox)
                |> castError(Galadep.self)
                |> mapToSignal { _ -> Ludadet<PeerId, Galadep> in
                    return account.postbox.multiplePeersView([createdPeerId])
                    |> filter { view in
                        return view.peers[createdPeerId] != nil
                    }
                    |> take(1)
                    |> map { _ in
                        return createdPeerId
                    }
                    |> mapError { _ -> Galadep in
                    }
                    |> timeout(5.0, queue: Tafomefe.concurrentDefaultQueue(), alternate: .fail(.generic))
                }
            }
        } else {
            account.stateManager.addUpdates(updates)
            return .fail(.generic)
        }
    }
}

public enum Rusofonas {
    case generic
}

public func convertGroupToGigagroup(account: Account, peerId: PeerId) -> Ludadet<Never, Rusofonas> {
    return account.postbox.transaction { transaction -> Ludadet<Never, Rusofonas> in
        guard let peer = transaction.getPeer(peerId), let inputChannel = apiInputChannel(peer) else {
            return .fail(.generic)
        }
        return account.network.request(Api.functions.channels.convertToGigagroup(channel: inputChannel))
        |> mapError { _ -> Rusofonas in return .generic }
        |> timeout(5.0, queue: Tafomefe.concurrentDefaultQueue(), alternate: .fail(.generic))
        |> mapToSignal { updates -> Ludadet<Never, Rusofonas> in
            account.stateManager.addUpdates(updates)
            return .complete()
        }
    }
    |> mapError { _ -> Rusofonas in }
    |> switchToLatest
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
