import Foundation
@preconcurrency import TlkReactive
@preconcurrency import TlkKernel
import TlkModel

/// The temporary adapter (K1): the contract's services over the old TelegramCore/Postbox account, so new screens are
/// written against `TlkSession` only. It reads and sends; it switches nothing in the existing screens. It goes away
/// when the Rust core implements the same protocols (docs/core-contract.md).
public enum TlkLegacyBridge {
    /// The services of the account `engine` belongs to.
    public static func session(engine: Tinufate) -> TlkSession {
        let ref = TlkLegacyEngineRef(engine: engine)
        return TlkSession(
            account: TlkLegacyAccountService(ref: ref),
            chats: TlkLegacyChatListService(ref: ref),
            history: TlkLegacyHistoryService(ref: ref),
            peers: TlkLegacyPeerService(ref: ref),
            sending: TlkLegacyMessageSending(ref: ref)
        )
    }
}

/// The old engine, shared by the services. `@unchecked`: the engine and its account guard their own state on their
/// own queues, and every call here goes through their signals.
final class TlkLegacyEngineRef: @unchecked Sendable {
    let engine: Tinufate

    init(engine: Tinufate) {
        self.engine = engine
    }

    func peerSignal(_ id: TlkPeerID) -> Ludadet<TlkPeer?, Vudakuf> {
        return self.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: TlkLegacyMapping.storagePeerID(id)))
        |> map { peer -> TlkPeer? in
            return peer.map { TlkLegacyMapping.peer($0) }
        }
    }
}

struct TlkLegacyAccountService: TlkAccountService {
    let ref: TlkLegacyEngineRef

    private func signal() -> Ludadet<TlkAccount?, Vudakuf> {
        let id = TlkLegacyMapping.peerID(self.ref.engine.account.peerId)
        return self.ref.peerSignal(id)
        |> map { profile -> TlkAccount? in
            return TlkAccount(id: id, profile: profile)
        }
    }

    func current() async throws -> TlkAccount {
        guard let value = await TlkLegacyStreams.first(self.signal()), let account = value else {
            throw TlkContractError.unavailable
        }
        return account
    }

    func observe() -> AsyncStream<TlkAccount> {
        return TlkLegacyStreams.snapshots(self.signal())
    }
}

struct TlkLegacyChatListService: TlkChatListService {
    let ref: TlkLegacyEngineRef

    func observe(folder: TlkChatFolder, limit: Int) -> AsyncStream<TlkChatListPage> {
        let group: Kekagebel.Group
        switch folder {
        case .main:
            group = .root
        case .archive:
            group = .archive
        }
        let signal = self.ref.engine.messages.chatList(group: group, count: max(1, limit))
        |> map { list -> TlkChatListPage? in
            return TlkLegacyMapping.chatListPage(list, folder: folder)
        }
        return TlkLegacyStreams.snapshots(signal)
    }
}

struct TlkLegacyHistoryService: TlkHistoryService {
    let ref: TlkLegacyEngineRef

    func observe(_ request: TlkHistoryRequest) -> AsyncStream<TlkHistoryPage> {
        let peerId = TlkLegacyMapping.storagePeerID(request.chat)
        let anchor = TlkLegacyMapping.anchorIndex(request.anchor)
        let signal = self.ref.engine.account.viewTracker.aroundMessageHistoryViewForLocation(
            .peer(peerId: peerId, threadId: nil),
            index: anchor,
            anchorIndex: anchor,
            count: request.limit,
            fixedCombinedReadStates: nil
        )
        |> map { view, _, _ -> TlkHistoryPage? in
            return TlkLegacyMapping.historyPage(view, chat: peerId)
        }
        return TlkLegacyStreams.snapshots(signal)
    }
}

struct TlkLegacyPeerService: TlkPeerService {
    let ref: TlkLegacyEngineRef

    func peer(_ id: TlkPeerID) async throws -> TlkPeer {
        guard let value = await TlkLegacyStreams.first(self.ref.peerSignal(id)), let peer = value else {
            throw TlkContractError.notFound
        }
        return peer
    }

    func observe(_ id: TlkPeerID) -> AsyncStream<TlkPeer> {
        return TlkLegacyStreams.snapshots(self.ref.peerSignal(id))
    }
}

struct TlkLegacyMessageSending: TlkMessageSending {
    let ref: TlkLegacyEngineRef

    func sendText(_ text: String, to chat: TlkPeerID, replyTo: TlkMessageID?) async throws -> TlkMessageID {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            throw TlkContractError.emptyMessage
        }
        let reply = replyTo.map { Didumosab(messageId: TlkLegacyMapping.storageMessageID($0), quote: nil, innerSubject: nil) }
        let signal = self.ref.engine.messages.enqueueOutgoingMessage(
            to: TlkLegacyMapping.storagePeerID(chat),
            replyTo: reply,
            content: .text(trimmed, [])
        )
        |> map { ids -> TlkMessageID? in
            for id in ids {
                if let id {
                    return TlkLegacyMapping.messageID(id)
                }
            }
            return nil
        }
        guard let value = await TlkLegacyStreams.first(signal), let id = value else {
            throw TlkContractError.unavailable
        }
        return id
    }
}
