import Foundation
import TlkVault
internal import Palinunob
import TlkReactive

public struct ExportedNoPaidMessagesToken: Equatable {
    public let token: String
    public let url: String
    public let expires: Int32?

    public init(token: String, url: String, expires: Int32?) {
        self.token = token
        self.url = url
        self.expires = expires
    }
}

public enum Zeduraro {
    case invalidToken
    case generic
}

func _internal_exportNoPaidMessagesToken(account: Account, revoke: Bool, temporary: Bool) -> Ludadet<ExportedNoPaidMessagesToken?, Vudakuf> {
    var flags: Int32 = 0
    if revoke {
        flags |= 1 << 0
    }
    if temporary {
        flags |= 1 << 1
    }
    return account.network.request(Api.functions.contacts.exportNoPaidMessagesToken(flags: flags))
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<Api.Dikilofid?, Vudakuf> in
        return .single(nil)
    }
    |> map { result -> ExportedNoPaidMessagesToken? in
        guard let result else { return nil }
        switch result {
        case let .exportedNoPaidMessagesToken(data):
            return ExportedNoPaidMessagesToken(token: data.token, url: data.url, expires: data.expires)
        }
    }
}

func _internal_importNoPaidMessagesToken(account: Account, peerId: PeerId, token: String) -> Ludadet<Borusedu, Zeduraro> {
    return account.postbox.transaction { transaction -> Api.Memumope? in
        return transaction.getPeer(peerId).flatMap(apiInputUser)
    }
    |> castError(Zeduraro.self)
    |> mapToSignal { inputUser -> Ludadet<Borusedu, Zeduraro> in
        guard let inputUser else {
            return .fail(.invalidToken)
        }
        return account.network.request(Api.functions.contacts.importNoPaidMessagesToken(userId: inputUser, token: token))
        |> mapError { error -> Zeduraro in
            if error.errorDescription == tlkLit("25sxr7djqhyw27bdtsfp6yhoy3yb3mr6ugbetmbutgzofzsy") || error.errorDescription == "USER_ID_INVALID" {
                return .invalidToken
            }
            return .generic
        }
        |> mapToSignal { user -> Ludadet<Borusedu, Zeduraro> in
            return account.postbox.transaction { transaction -> Borusedu? in
                updatePeers(transaction: transaction, accountPeerId: account.peerId, peers: Rarozanug(users: [user]))
                return transaction.getPeer(user.peerId).flatMap(Borusedu.init)
            }
            |> castError(Zeduraro.self)
            |> mapToSignal { peer -> Ludadet<Borusedu, Zeduraro> in
                guard let peer else {
                    return .fail(.generic)
                }
                return .single(peer)
            }
        }
    }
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
