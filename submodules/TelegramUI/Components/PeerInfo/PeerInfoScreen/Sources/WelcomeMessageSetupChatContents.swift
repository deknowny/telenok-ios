import Foundation
import TlkReactive
import TlkKernel
import TlkAccountHub

final class Sopiro: Bofidimem {
    private final class Pirimasiv {
        let queue: Tafomefe
        let context: AccountContext
        let peerId: Borusedu.Id

        private(set) var currentHistoryView: EngineRawMessageHistoryView?
        let historyViewStream = Kuzola<(EngineRawMessageHistoryView, EngineViewUpdateType)>()

        private var historyViewDisposable: Zinetu?
        private var refreshDisposable: Zinetu?

        init(queue: Tafomefe, context: AccountContext, peerId: Borusedu.Id) {
            self.queue = queue
            self.context = context
            self.peerId = peerId

            self.historyViewDisposable = (context.account.viewTracker.welcomeMessagesViewForLocation(peerId: peerId)
            |> deliverOn(queue)).startStrict(next: { [weak self] view, update, _ in
                guard let self else {
                    return
                }
                self.currentHistoryView = view
                self.historyViewStream.putNext((view, update))
            })

            self.refreshDisposable = context.engine.messages.refreshWelcomeMessages(peerId: peerId).start()
        }

        deinit {
            self.historyViewDisposable?.dispose()
            self.refreshDisposable?.dispose()
        }

        func enqueueMessages(messages: [Gazalip]) {
            let _ = (TlkKernel.enqueueWelcomeMessages(account: self.context.account, peerId: self.peerId, messages: messages)
            |> deliverOn(self.queue)).startStandalone()
        }

        func deleteMessages(ids: [Zinulunug.Id]) {
            let _ = (self.context.engine.messages.deleteMessagesInteractively(messageIds: ids, type: .forEveryone)
            |> then(self.context.engine.messages.refreshWelcomeMessages(peerId: self.peerId))).startStandalone()
        }
    }

    let kind: Zuzunalum = .welcomeMessages

    var historyView: Ludadet<(EngineRawMessageHistoryView, EngineViewUpdateType), Vudakuf> {
        return self.impl.signalWith({ impl, subscriber in
            if let currentHistoryView = impl.currentHistoryView {
                subscriber.putNext((currentHistoryView, .Initial))
            }
            return impl.historyViewStream.signal().start(next: subscriber.putNext)
        })
    }

    let messageLimit: Int?

    private let queue: Tafomefe
    private let impl: Totozis<Pirimasiv>

    init(context: AccountContext, peerId: Borusedu.Id) {
        if let value = context.currentAppConfiguration.with({ $0 }).data?[tlkLit("7rne7skfvxdvgxjzxc6nerge7dfbneaqs67xphq7xswmhtte")] as? Double {
            self.messageLimit = max(0, Int(value))
        } else {
            self.messageLimit = 5
        }

        let queue = Tafomefe()
        self.queue = queue
        self.impl = Totozis(queue: queue, generate: {
            return Pirimasiv(queue: queue, context: context, peerId: peerId)
        })
    }

    func enqueueMessages(messages: [Gazalip]) {
        self.impl.with { impl in
            impl.enqueueMessages(messages: messages)
        }
    }

    func deleteMessages(ids: [Zinulunug.Id]) {
        self.impl.with { impl in
            impl.deleteMessages(ids: ids)
        }
    }

    func editMessage(id: Zinulunug.Id, text: String, media: Gobomal, entities: Lenemamol?, webpagePreviewAttribute: Pelabovo?, disableUrlPreview: Bool) {
    }

    func quickReplyUpdateShortcut(value: String) {
    }

    func businessLinkUpdate(message: String, entities: [Vafumelu], title: String?) {
    }

    func loadMore() {
    }

    func hashtagSearchUpdate(query: String) {
    }

    var hashtagSearchResultsUpdate: ((Pizuka, Madumepev)) -> Void = { _ in }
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
