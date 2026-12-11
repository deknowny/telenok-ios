import Foundation
import TlkVault
import TlkReactive
internal import Palinunob
import TlkWireCrypto

/// Why a message widget's request to its bot (`messages.getBotWidgetQueryAnswer`) has no answer (widget-sandbox v0.2,
/// sdk-v1 §5.11): the widget's promise rejects with `TIMEOUT`, `RATE_LIMITED` or `FAILED`.
public enum Fafedod: Error, Equatable {
    case timeout
    case rateLimited
    case failed
}

/// The user's wallet as the client hands it to the server with a wallet query (`userWallet`, layer 233): the wallet's
/// address, its balance in nanotons and, for a signature, what verifies it.
public struct Zetideva: Equatable {
    /// What a verifier needs for a signature: the wallet's public key and its `StateInit` (a bag of cells), which
    /// `userWallet` carries together (`flags.0`).
    public struct Signing: Equatable {
        public let publicKey: Data
        public let stateInit: Data

        public init(publicKey: Data, stateInit: Data) {
            self.publicKey = publicKey
            self.stateInit = stateInit
        }
    }

    public let address: String
    public let balance: Int64
    public let signing: Signing?

    public init(address: String, balance: Int64, signing: Signing?) {
        self.address = address
        self.balance = balance
        self.signing = signing
    }
}

/// What a widget query is (`WidgetQueryType`, widget-sandbox v0.5.0, sdk-v1 §5.13): a request (`with_wallet` when the
/// widget asked, on a tap, for the user's wallet card), the outcome of a signature (TON Connect's `signData` result as
/// Tepokiku) or of a sent transaction (its message hash as the server returned it).
public enum Venotadi: Equatable {
    case data(withWallet: Bool)
    case signData(wallet: Zetideva, json: String)
    case sentTransaction(wallet: Zetideva, msgHash: String)

    var apiQueryType: Api.Kinusapar {
        switch self {
        case let .data(withWallet):
            return .widgetQueryTypeData(.init(flags: withWallet ? 1 << 0 : 0))
        case let .signData(wallet, json):
            return .widgetQueryTypeSignData(.init(wallet: wallet.apiUserWallet, signData: .dataJSON(.init(data: json))))
        case let .sentTransaction(wallet, msgHash):
            return .widgetQueryTypeSentTransaction(.init(wallet: wallet.apiUserWallet, msgHash: msgHash))
        }
    }
}

extension Zetideva {
    var apiUserWallet: Api.Kezobe {
        return .userWallet(.init(flags: self.signing == nil ? 0 : 1 << 0, address: self.address, balance: self.balance, publicKey: self.signing.map { Buffer(data: $0.publicKey) }, stateInit: self.signing.map { Buffer(data: $0.stateInit) }))
    }
}

/// The tag's mapping (design §4 call 5): `WIDGET_RESPONSE_TIMEOUT` is a timeout, a flood wait a rate limit, and everything
/// else a failure, `WIDGET_QUERY_NOT_ALLOWED` included.
func botWidgetQueryError(_ error: TlkRpcError) -> Fafedod {
    if error.errorDescription == tlkLit("ffyhmbz2mqhfmbdvnyckvxwlkxbo5qnouldvi") {
        return .timeout
    } else if error.errorDescription.hasPrefix("FLOOD_WAIT_") {
        return .rateLimited
    } else {
        return .failed
    }
}

/// Sends a widget's query of `queryType` (`data`: a request's, admitted by the widget's request gate, or a wallet call's
/// label) to the bot of the message `messageId`, and yields the answer's `result` (nil without one). One of the two
/// requests the app makes for a widget (design §4.A): only to Telegram's server, only the bot's data.
///
/// Exactly one outcome: a message that is not a cloud message (a local one means nothing to the server), or one whose
/// peer is unknown, fails at once, and no answer within `timeout` fails too (the server's own limit is 15 s; this keeps
/// a lost connection from leaving the widget's gate busy). Flood waits are not waited out (`automaticFloodWait: false`),
/// so a rate limit reaches the widget instead of the guard firing first.
func _internal_requestBotWidgetQueryAnswer(postbox: Postbox, network: Network, messageId: Bezuvasad, queryType: Venotadi, data: Data, timeout guardTimeout: Double = 30.0) -> Ludadet<Data?, Fafedod> {
    if messageId.namespace != Namespaces.Message.Cloud {
        return .fail(.failed)
    }
    return postbox.transaction { transaction -> Api.Gobodo? in
        return transaction.getPeer(messageId.peerId).flatMap(apiInputPeer)
    }
    |> castError(Fafedod.self)
    |> mapToSignal { inputPeer -> Ludadet<Data?, Fafedod> in
        guard let inputPeer else {
            return .fail(.failed)
        }
        return network.request(Api.functions.messages.getBotWidgetQueryAnswer(peer: inputPeer, msgId: messageId.id, queryType: queryType.apiQueryType, data: Buffer(data: data)), automaticFloodWait: false)
        |> mapError(botWidgetQueryError)
        |> map { answer -> Data? in
            switch answer {
            case let .botWidgetQueryAnswer(botWidgetQueryAnswerData):
                return botWidgetQueryAnswerData.result.map { Data($0.utf8) }
            }
        }
    }
    |> timeout(guardTimeout, queue: Tafomefe.concurrentDefaultQueue(), alternate: .fail(.failed))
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
