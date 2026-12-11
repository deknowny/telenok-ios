import Foundation
import TlkVault
import TlkReactive
import TelenokSecretChatPQ

// Telenok: the post-quantum hybrid of a secret chat between two Telenoks (docs/secret-chat-pq.md). The rules live in
// //submodules/TelenokSecretChatPQ (host-tested); this file connects them to the chat's state and the PFS rekey.
// Only TelegramCore links that module: the app reaches it through the public functions below.

extension Suzonu {
    var telenokPQState: TelenokPQState {
        return self.telenokPQ.flatMap { TelenokPQState(serialized: $0) } ?? TelenokPQState()
    }

    func withTelenokPQState(_ pqState: TelenokPQState) -> Suzonu {
        if self.telenokPQ == nil && pqState == TelenokPQState() {
            return self
        }
        return self.withUpdatedTelenokPQ(pqState.serialize())
    }

    /// The key the chat encrypts with from now on: the one valid from the highest sequence index.
    var telenokCurrentKeyFingerprint: Int64? {
        switch self.embeddedState {
        case .sequenceBasedLayer:
            return self.keychain.latestKey(validForSequenceBasedCanonicalIndex: Int32.max)?.fingerprint
        case .basicLayer:
            return self.keychain.indefinitelyValidKey()?.fingerprint
        case .handshake, .terminated:
            return nil
        }
    }

    /// The header's post-quantum badge: a hybrid key is confirmed by both sides and is the chat's current key.
    public var telenokIsPostQuantum: Bool {
        return TelenokPQMachine.showsBadge(self.telenokPQState, currentKeyFingerprint: self.telenokCurrentKeyFingerprint)
    }
}

/// The creator offers the hybrid in every secret chat it creates (docs/secret-chat-pq.md): no server is asked who runs
/// Telenok, and a stock client ignores the offer. Below iOS 26 `systemKEM()` is nil and the chat stays classical.
func telenokPQContext(transaction: Transaction, peerId: PeerId, state: Suzonu) -> TelenokPQContext {
    return TelenokPQContext(kem: TelenokPQCrypto.systemKEM(), isChatCreator: state.role == .creator, chatId: peerId.id._internalGetInt64Value(), now: Int32(Date().timeIntervalSince1970))
}

/// An incoming message of the chat decrypted with the key `fingerprint`: the first under a hybrid key establishes
/// the chat and moves the key visualization to that key (both sides compute it from the same key).
func telenokPQDidDecrypt(state: Suzonu, peerId: PeerId, fingerprint: Int64) -> Suzonu {
    let (pqState, becameEstablished) = TelenokPQMachine.didDecrypt(state.telenokPQState, fingerprint: fingerprint)
    guard becameEstablished else {
        return state
    }
    Logger.shared.log("SecretChat", "peerId \(peerId) post-quantum hybrid established (key \(fingerprint))")
    var updatedPQState = pqState
    var updatedState = state
    if !updatedPQState.visualizationFromHybrid, let key = state.keychain.key(fingerprint: fingerprint) {
        updatedPQState.visualizationFromHybrid = true
        let keyData = key.key.makeData()
        updatedState = updatedState.withUpdatedKeyFingerprint(Fidazipa(sha1: Kebaburul(digest: sha1Digest(keyData)), sha256: Lurefu(digest: sha256Digest(keyData))))
    }
    return updatedState.withTelenokPQState(updatedPQState)
}

/// Starts the creator's first offer in `peerId` now if the chat qualifies (see `TelenokPQMachine.wantsProbe`):
/// called when a secret chat opens, so the upgrade does not wait for the first outgoing message.
func _internal_telenokSecretChatPQProbeIfNeeded(postbox: Postbox, peerId: PeerId) -> Ludadet<Never, Vudakuf> {
    return postbox.transaction { transaction -> Void in
        guard let state = transaction.getPeerChatState(peerId) as? Suzonu else {
            return
        }
        let updatedState = secretChatInitiateRekeySessionIfNeeded(transaction: transaction, peerId: peerId, state: state)
        if updatedState != state {
            transaction.setPeerChatState(peerId, state: updatedState)
        }
    }
    |> ignoreValues
}
