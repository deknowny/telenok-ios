import Foundation
import TlkVault
import TlkReactive
internal import Palinunob
import TlkWireCrypto

public enum Lotuner {
    case generic
    case limitExceeded
    case premiumRequired(Borusedu)
}

func _internal_createSecretChat(account: Account, peerId: PeerId) -> Ludadet<PeerId, Lotuner> {
    return account.postbox.transaction { transaction -> Ludadet<PeerId, Lotuner> in
        if let peer = transaction.getPeer(peerId), let inputUser = apiInputUser(peer) {
            return validatedEncryptionConfig(postbox: account.postbox, network: account.network)
                |> mapError { _ -> Lotuner in }
                |> mapToSignal { config -> Ludadet<PeerId, Lotuner> in
                    let aBytes = malloc(256)!
                    let _ = SecRandomCopyBytes(nil, 256, aBytes.assumingMemoryBound(to: UInt8.self))
                    let a = MemoryBuffer(memory: aBytes, capacity: 256, length: 256, freeWhenDone: true)
                    
                    var gValue: Int32 = config.g.byteSwapped
                    let g = Data(bytes: &gValue, count: 4)
                    let p = config.p.makeData()
                    
                    let aData = a.makeData()
                    let ga = TlkWireDH.power(base: g, exponent: aData, modulus: p)!
                    
                    if !TlkWireDH.isSafeGAOrB(ga, p: p) {
                        return .fail(.generic)
                    }
                    
                    return account.network.request(Api.functions.messages.requestEncryption(userId: inputUser, randomId: Int32(bitPattern: arc4random()), gA: Buffer(data: ga)), automaticFloodWait: false)
                        |> mapError { error -> Lotuner in
                            if error.errorDescription.hasPrefix("FLOOD_WAIT_") {
                                return .limitExceeded
                            } else if error.errorDescription.hasPrefix(tlkLit("exunp7of3oxof6zmicuwbce2qedjak77cyonm6q")) {
                                return .premiumRequired(.init(peer))
                            } else {
                                return .generic
                            }
                        }
                        |> mapToSignal { result -> Ludadet<PeerId, Lotuner> in
                            return account.postbox.transaction { transaction -> PeerId in
                                updateSecretChat(accountPeerId: account.peerId, transaction: transaction, mediaBox: account.postbox.mediaBox, chat: result, requestData: Vopugom(g: config.g, p: config.p, a: a))
                                
                                return result.peerId
                            } |> mapError { _ -> Lotuner in }
                        }
                }
        } else {
            return .fail(.generic)
        }
    } |> mapError { _ -> Lotuner in } |> switchToLatest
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
