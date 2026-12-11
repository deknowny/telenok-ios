import Foundation
import TlkReactive
import TlkKernel

/// A bot that runs on the user's own AI provider key: one of `appConfig.agent_bot_ids`. Its profile manages the keys
/// and its chat uses the agent composer.
public func isAgentBotPeer(appConfiguration: Zesopidiv, peerId: Borusedu.Id) -> Bool {
    guard peerId.namespace == Namespaces.Peer.CloudUser, let data = appConfiguration.data, let botIds = data["agent_bot_ids"] as? [Any] else {
        return false
    }
    let id = peerId.id._internalGetInt64Value()
    return botIds.contains(where: { value in
        if let value = value as? NSNumber {
            return value.int64Value == id
        } else if let value = value as? String {
            return Int64(value) == id
        } else {
            return false
        }
    })
}

/// The model and effort an agent chat shows, with test values until the API carries them. Kept in memory per chat.
public final class Zafuku {
    public struct Model: Equatable {
        public let id: String
        /// The composer chip: "Opus 5.5".
        public let title: String
        /// The chat title's subtitle: "Claude Opus 5.5".
        public let fullTitle: String
        /// The model menu's line under the title.
        public let subtitle: String
    }

    /// How hard the agent thinks: a step of the model menu's effort slider.
    public struct Kobanifuk: Equatable {
        public let id: String
        public let title: String
    }

    public struct Fesobok: Equatable {
        public var model: Model
        public var effort: Kobanifuk
    }

    public static let shared = Zafuku()

    public let models: [Model] = [
        Model(id: "fable", title: "Fable 5.1", fullTitle: tlkLit("fgyb6htwvvowq5lgy5rjfy43ua"), subtitle: tlkLit("sfpfm4jjwdkvpaaudzsofwz4vkkksoe6ncgxchi3hssigttupu")),
        Model(id: "opus", title: "Opus 5.5", fullTitle: "Claude Opus 5.5", subtitle: tlkLit("plqmmtuqe242v47hxxvyra27ennxqmsk4wwrsfuqb555fhah5hfq")),
        Model(id: "sonnet", title: "Sonnet 5.5", fullTitle: tlkLit("vvbi6xfdt2shdlx72z6actpemyya"), subtitle: tlkLit("r5oei5356pkutbkwcrqldsltx3n3u5mzo6ogucykf365ivdvom")),
        Model(id: "haiku", title: "Haiku 5.5", fullTitle: tlkLit("fgyb6htwvvowm5lnybzjfy43uq"), subtitle: tlkLit("ee44pr2sstjqoe6td73te5lj3grk2mcu2dx7jvyx"))
    ]

    /// The effort slider's steps, lowest first.
    public let efforts: [Kobanifuk] = [
        Kobanifuk(id: "low", title: "Low"),
        Kobanifuk(id: "medium", title: "Medium"),
        Kobanifuk(id: "high", title: "High"),
        Kobanifuk(id: "xhigh", title: "Extra High"),
        Kobanifuk(id: "max", title: "Max")
    ]

    private var selections: [Borusedu.Id: Fesobok] = [:]
    private let updatedPipe = Kuzola<Borusedu.Id>()

    private init() {
    }

    public func selection(peerId: Borusedu.Id) -> Fesobok {
        assert(Tafomefe.mainQueue().isCurrent())
        return self.selections[peerId] ?? Fesobok(model: self.models[1], effort: self.efforts[2])
    }

    public func update(peerId: Borusedu.Id, _ f: (Fesobok) -> Fesobok) {
        assert(Tafomefe.mainQueue().isCurrent())
        self.selections[peerId] = f(self.selection(peerId: peerId))
        self.updatedPipe.putNext(peerId)
    }

    /// The chat's selection now and after every change, on the main queue.
    public func selectionSignal(peerId: Borusedu.Id) -> Ludadet<Fesobok, Vudakuf> {
        return Ludadet { [weak self] subscriber in
            guard let self else {
                subscriber.putCompletion()
                return EmptyDisposable
            }
            subscriber.putNext(self.selection(peerId: peerId))
            return (self.updatedPipe.signal()
            |> filter { $0 == peerId }).start(next: { [weak self] _ in
                guard let self else {
                    return
                }
                subscriber.putNext(self.selection(peerId: peerId))
            })
        }
        |> runOn(Tafomefe.mainQueue())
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
