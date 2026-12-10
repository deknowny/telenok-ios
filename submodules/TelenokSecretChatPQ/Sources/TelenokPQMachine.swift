import Foundation

/// What the chat knows about the other side and this device when a decision is made.
public struct TelenokPQContext {
    /// This device can do ML-KEM-768 (iOS 26+): `TelenokPQCrypto.systemKEM() != nil`.
    public var kem: TelenokKEM?
    /// We created the chat. The creator offers in every chat it creates (nobody asks a server who runs Telenok: a
    /// stock client ignores the offer); only the creator does, so two Telenoks never both start the first rekey.
    public var isChatCreator: Bool
    /// The secret chat's id, the same on both sides (bound into the hybrid key).
    public var chatId: Int64
    /// Unix time, for the offer's timeout.
    public var now: Int32

    public init(kem: TelenokKEM?, isChatCreator: Bool, chatId: Int64, now: Int32) {
        self.kem = kem
        self.isChatCreator = isChatCreator
        self.chatId = chatId
        self.now = now
    }
}

/// How the initiator of a PFS rekey takes the peer's `acceptKey`.
public enum TelenokPQAcceptResolution: Equatable {
    /// The peer's fingerprint is the hybrid key's: install it.
    case hybrid(key: Data, fingerprint: Int64)
    /// The peer answered classically: install the DH key as stock Telegram does.
    case classical(key: Data, fingerprint: Int64)
    /// Neither matches, or a classical answer in a chat that is already hybrid (no downgrade): abort the exchange;
    /// the chat keeps its current key.
    case reject
}

/// What the responder does with the peer's `requestKey`.
public enum TelenokPQResponse: Equatable {
    /// Accept classically (the peer made no offer for this exchange).
    case classical
    /// Accept, sending this payload (`TelenokPQMessage.accept`) right before the `acceptKey`.
    case hybrid(acceptPayload: Data)
    /// Refuse the exchange: a hybrid chat does not take a classical rekey.
    case abort
}

/// The hybrid's rules, as pure functions over `TelenokPQState`. The exchange rides on Telegram's PFS rekey
/// (`SecretChatRekeySession.swift`): the offer goes right before our `requestKey`, the accept right before the peer's
/// `acceptKey`, and both sides derive the exchange's key as `TelenokPQCrypto.hybridKey(DH key, ML-KEM secret)`. The
/// fingerprints in `acceptKey`/`commitKey` are then the hybrid key's, so the rekey's own check confirms that both
/// sides have it, and the key switch stays as atomic as a stock rekey.
public enum TelenokPQMachine {
    /// How long an unanswered offer keeps the chat trying: a rekey is answered as soon as the peer's device is
    /// online, so three days cover a phone left off over a weekend. After that the chat is `declined` (no new
    /// offers); the offer itself is kept, so a late accept still makes the chat hybrid.
    public static let offerTimeout: Int32 = 72 * 60 * 60

    /// Whether to start a rekey right now only to make the first offer (the chat's first key is plain DH).
    public static func wantsProbe(_ state: TelenokPQState, context: TelenokPQContext) -> Bool {
        return state.status == .none && state.offer == nil && context.kem != nil && context.isChatCreator
    }

    /// We start the rekey `exchangeId`. Returns the offer payload to send right before its `requestKey`, if any.
    public static func startExchange(_ state: TelenokPQState, exchangeId: Int64, context: TelenokPQContext) -> (TelenokPQState, offerPayload: Data?) {
        var state = expire(state, now: context.now)
        guard let kem = context.kem else {
            return (state, nil)
        }
        // Once a hybrid key exists every rekey of either side is hybrid; before that only the creator's first offer.
        let offers: Bool
        switch state.status {
        case .established:
            offers = true
        case .none, .probing:
            offers = !state.hybridFingerprints.isEmpty || (state.status == .none && context.isChatCreator)
        case .declined:
            offers = false
        }
        guard offers, let (privateKey, publicKey) = try? kem.generate() else {
            return (state, nil)
        }
        state.offer = TelenokPQState.Offer(exchangeId: exchangeId, privateKey: privateKey, publicKey: publicKey, createdAt: context.now)
        state.receivedAccept = nil
        if state.status == .none {
            state.status = .probing
        }
        return (state, TelenokPQMessage.offer(exchangeId: exchangeId, publicKey: publicKey).serialize())
    }

    /// A payload arrived (in sequence order). Anything not about a current exchange is dropped.
    public static func receive(_ state: TelenokPQState, payload: Data, context: TelenokPQContext) -> TelenokPQState {
        guard let message = TelenokPQMessage.parse(payload) else {
            return state
        }
        var state = state
        switch message {
        case let .offer(exchangeId, publicKey):
            if context.kem != nil {
                state.receivedOffer = TelenokPQState.Received(exchangeId: exchangeId, data: publicKey)
            }
        case let .accept(exchangeId, ciphertext):
            if state.offer?.exchangeId == exchangeId {
                state.receivedAccept = TelenokPQState.Received(exchangeId: exchangeId, data: ciphertext)
            }
        }
        return state
    }

    /// We accept the peer's rekey `exchangeId`.
    public static func respond(_ state: TelenokPQState, exchangeId: Int64, context: TelenokPQContext) -> (TelenokPQState, TelenokPQResponse) {
        var state = state
        let offer = state.receivedOffer
        state.receivedOffer = nil
        if let offer, offer.exchangeId == exchangeId, let kem = context.kem, let (sharedSecret, ciphertext) = try? kem.encapsulate(publicKey: offer.data) {
            state.responder = TelenokPQState.Responder(exchangeId: exchangeId, sharedSecret: sharedSecret, publicKey: offer.data, ciphertext: ciphertext)
            return (state, .hybrid(acceptPayload: TelenokPQMessage.accept(exchangeId: exchangeId, ciphertext: ciphertext).serialize()))
        }
        if state.status == .established {
            return (state, .abort)
        }
        if state.responder?.exchangeId == exchangeId {
            state.responder = nil
        }
        return (state, .classical)
    }

    /// The responder's key for its `acceptKey` of `exchangeId` (built when the message is sent, and again on a
    /// resend): the hybrid key when it accepted with a payload, the DH key otherwise.
    public static func responderKey(_ state: TelenokPQState, exchangeId: Int64, dhKey: Data, context: TelenokPQContext) -> Data {
        guard let responder = state.responder, responder.exchangeId == exchangeId else {
            return dhKey
        }
        return TelenokPQCrypto.hybridKey(dhKey: dhKey, sharedSecret: responder.sharedSecret, chatId: context.chatId, exchangeId: exchangeId, publicKey: responder.publicKey, ciphertext: responder.ciphertext)
    }

    /// The peer's `acceptKey` of our rekey `exchangeId` carries `remoteFingerprint`; `dhKey` is the DH key we derived.
    public static func resolveAccept(_ state: TelenokPQState, exchangeId: Int64, dhKey: Data, remoteFingerprint: Int64, context: TelenokPQContext) -> (TelenokPQState, TelenokPQAcceptResolution) {
        var state = state
        if let offer = state.offer, offer.exchangeId == exchangeId, let accept = state.receivedAccept, accept.exchangeId == exchangeId, let kem = context.kem, let sharedSecret = try? kem.decapsulate(privateKey: offer.privateKey, ciphertext: accept.data) {
            let key = TelenokPQCrypto.hybridKey(dhKey: dhKey, sharedSecret: sharedSecret, chatId: context.chatId, exchangeId: exchangeId, publicKey: offer.publicKey, ciphertext: accept.data)
            let fingerprint = TelenokPQCrypto.keyFingerprint(key)
            if fingerprint == remoteFingerprint {
                state.offer = nil
                state.receivedAccept = nil
                state.addHybridFingerprint(fingerprint)
                return (state, .hybrid(key: key, fingerprint: fingerprint))
            }
        }
        let classicalFingerprint = TelenokPQCrypto.keyFingerprint(dhKey)
        guard classicalFingerprint == remoteFingerprint, state.status != .established else {
            return (abortExchange(state, exchangeId: exchangeId), .reject)
        }
        if state.offer?.exchangeId == exchangeId {
            state.offer = nil
            state.receivedAccept = nil
            state.status = .declined
        }
        return (state, .classical(key: dhKey, fingerprint: classicalFingerprint))
    }

    /// The peer committed our accepted exchange `exchangeId` with `fingerprint` (the key is now installed).
    public static func responderCommitted(_ state: TelenokPQState, exchangeId: Int64, fingerprint: Int64) -> TelenokPQState {
        var state = state
        if let responder = state.responder, responder.exchangeId == exchangeId {
            state.responder = nil
            state.addHybridFingerprint(fingerprint)
        }
        return state
    }

    /// The exchange was aborted (by either side, or lost a rekey race): forget its KEM material. An abandoned first
    /// offer lets the creator offer again on its next rekey.
    public static func abortExchange(_ state: TelenokPQState, exchangeId: Int64) -> TelenokPQState {
        var state = state
        if state.offer?.exchangeId == exchangeId {
            state.offer = nil
            state.receivedAccept = nil
            if state.status == .probing {
                state.status = .none
            }
        }
        if state.responder?.exchangeId == exchangeId {
            state.responder = nil
        }
        if state.receivedOffer?.exchangeId == exchangeId {
            state.receivedOffer = nil
        }
        return state
    }

    /// An incoming message decrypted with the key `fingerprint`. The first one under a hybrid key proves that the
    /// peer encrypts with it: the chat is then established. Returns whether this call established it.
    public static func didDecrypt(_ state: TelenokPQState, fingerprint: Int64) -> (TelenokPQState, becameEstablished: Bool) {
        guard state.status != .established, state.hybridFingerprints.contains(fingerprint) else {
            return (state, false)
        }
        var state = state
        state.status = .established
        return (state, true)
    }

    /// An offer unanswered for `offerTimeout` declines the chat (see there).
    public static func expire(_ state: TelenokPQState, now: Int32) -> TelenokPQState {
        guard state.status == .probing, let offer = state.offer, now - offer.createdAt >= offerTimeout else {
            return state
        }
        var state = state
        state.status = .declined
        return state
    }

    /// The header's post-quantum badge: shown only while the chat is established and encrypts with a hybrid key.
    public static func showsBadge(_ state: TelenokPQState, currentKeyFingerprint: Int64?) -> Bool {
        guard state.status == .established, let currentKeyFingerprint else {
            return false
        }
        return state.hybridFingerprints.contains(currentKeyFingerprint)
    }
}
