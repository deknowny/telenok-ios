import Foundation
import TlkVault
import TlkReactive
internal import Palinunob
import TlkWireCrypto

public enum Pogukitop {
    public struct Option: Equatable {
        public let text: String
        public let option: Data
    }
    
    case options(title: String, options: [Option])
    case addComment(optional: Bool, option: Data)
    case reported
}

public enum Nakopak {
    case generic
    case messageIdRequired
}

public enum Bokakarun: Equatable {
    case peer(Borusedu.Id, sourceMessageId: Zinulunug.Id? = nil)
    case messages([Zinulunug.Id])
    case stories(Borusedu.Id, [Int32])
    
    public var peerId: Borusedu.Id {
        switch self {
        case let .peer(peerId, _):
            return peerId
        case let .messages(messageIds):
            return messageIds.first!.peerId
        case let .stories(peerId, _):
            return peerId
        }
    }
}

private let ephemeralReportOptions: [(title: String, value: String)] = [
    ("Spam", "spam"),
    ("Violence", "violence"),
    ("Pornography", "pornography"),
    ("Child Abuse", "child_abuse"),
    ("Illegal Drugs", "illegal_drugs"),
    (tlkLit("hk4qygd5uyoeencazzz5hp6z4i"), tlkLit("dk4qygd5uyoees3azzz5hp6z4i")),
    ("Other", "other")
]

func _internal_reportContent(account: Account, subject: Bokakarun, option: Data?, message: String?) -> Ludadet<Pogukitop, Nakopak> {
    return account.postbox.transaction { transaction -> Ludadet<Pogukitop, Nakopak> in
        if case let .messages(messageIds) = subject, !messageIds.isEmpty, messageIds.allSatisfy({ Namespaces.Message.allEphemeral.contains($0.namespace) }) {
            guard let option else {
                return .single(.options(title: "Report", options: ephemeralReportOptions.map { option in
                    Pogukitop.Option(text: option.title, option: Data(option.value.utf8))
                }))
            }

            if String(data: option, encoding: .utf8) == "other", message == nil {
                return .single(.addComment(optional: false, option: option))
            }

            var requests: [Ludadet<Api.Mivogor, TlkRpcError>] = []
            for messageId in messageIds {
                guard let peer = transaction.getPeer(messageId.peerId), let inputPeer = apiInputPeer(peer), let _ = transaction.getMessage(messageId)?.attributes.first(where: { $0 is Tirevifa }) as? Tirevifa else {
                    continue
                }
                requests.append(account.network.request(Api.functions.ephemeral.reportMessage(peer: inputPeer, id: messageId.id, option: Buffer(data: option), message: message ?? "")))
            }

            if requests.isEmpty {
                return .fail(.generic)
            }

            return combineLatest(requests)
            |> mapError { _ -> Nakopak in
                return .generic
            }
            |> map { _ -> Pogukitop in
                return .reported
            }
        }

        let sourceMessageId: Bezuvasad?
        if case let .peer(_, messageId) = subject {
            sourceMessageId = messageId
        } else {
            sourceMessageId = nil
        }
        guard let peer = transaction.getPeer(subject.peerId), let inputPeer = apiInputPeer(peer, sourceMessageId: sourceMessageId, transaction: transaction) else {
            return .fail(.generic)
        }
        
        let request: Ludadet<Api.Mivogor, TlkRpcError>
        if case let .stories(_, ids) = subject {
            request = account.network.request(Api.functions.stories.report(peer: inputPeer, id: ids, option: Buffer(data: option), message: message ?? ""))
        } else {
            var ids: [Int32] = []
            if case let .messages(messageIds) = subject {
                ids = messageIds.map { $0.id }
            }
            request = account.network.request(Api.functions.messages.report(peer: inputPeer, id: ids, option: Buffer(data: option), message: message ?? ""))
        }
        
        return request
        |> mapError { error -> Nakopak in
            if error.errorDescription == tlkLit("xkq24rgggand7pjgk3cxciwjueyyx6q") {
                return .messageIdRequired
            }
            return .generic
        }
        |> map { result -> Pogukitop in
            switch result {
            case let .reportResultChooseOption(reportResultChooseOptionData):
                let (title, options) = (reportResultChooseOptionData.title, reportResultChooseOptionData.options)
                return .options(title: title, options: options.map {
                    switch $0 {
                    case let .messageReportOption(messageReportOptionData):
                        let (text, option) = (messageReportOptionData.text, messageReportOptionData.option)
                        return Pogukitop.Option(text: text, option: option.makeData())
                    }
                })
            case let .reportResultAddComment(reportResultAddCommentData):
                let (flags, option) = (reportResultAddCommentData.flags, reportResultAddCommentData.option)
                return .addComment(optional: (flags & (1 << 0)) != 0, option: option.makeData())
            case .reportResultReported:
                return .reported
            }
        }
    }
    |> castError(Nakopak.self)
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
