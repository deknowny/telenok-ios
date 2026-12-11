import Foundation
import CryptoKit
import TelenokSecretChatPQ

/// How long each side waits (seconds). The exchange runs after the DH handshake and before the call engine starts,
/// so every wait here is time the call spends «connecting».
public struct TelenokCallPQTimings: Equatable {
    /// Callee: nothing came from the caller yet (no offer, no engine data).
    public var offerWait: Double
    /// Caller: no answer to the offer.
    public var answerWait: Double
    /// Caller: the callee's engine already speaks and no answer came: the callee runs the DH key. A Telenok callee
    /// sends its answer before it starts its engine, so this only covers reordering on the way.
    public var engineDataGrace: Double
    /// Either side, with a peer that has made a hybrid call with us before: how long to wait before the call fails.
    public var strictWait: Double

    public init(offerWait: Double = 2.0, answerWait: Double = 4.0, engineDataGrace: Double = 0.6, strictWait: Double = 8.0) {
        self.offerWait = offerWait
        self.answerWait = answerWait
        self.engineDataGrace = engineDataGrace
        self.strictWait = strictWait
    }
}

public enum TelenokCallPQClassicalReason: String, Equatable {
    /// Caller: the callee's engine spoke and no answer came. Callee: the caller's engine spoke before any offer.
    case peerEngineFirst
    /// Nothing came in time.
    case timeout
    /// Callee: the offer came after its engine had started.
    case declined
}

public enum TelenokCallPQOutcome: Equatable {
    /// Start the engine with this key.
    case hybrid(key: Data, visualSeed: Data)
    /// Start the engine with the DH key, as Telegram does.
    case classical(TelenokCallPQClassicalReason)
    /// End the call: no downgrade.
    case failed(String)
}

public enum TelenokCallPQAction: Equatable {
    /// Send as call signaling data.
    case send(Data)
    /// The gate decided. Comes once, before any `deliverToEngine`.
    case resolve(TelenokCallPQOutcome)
    /// Engine data from the peer, in arrival order.
    case deliverToEngine(Data)
    /// After a classical start: the peer turns out to run the hybrid key, so the two engines cannot hear each other.
    case abort(String)
}

/// The exchange of one call, for one end (docs/call-pq.md). Pure: the caller feeds it the peer's signaling data and the
/// clock, and acts on what it returns.
///
/// Caller: sends an offer at once, then starts its engine on the callee's accept (hybrid), decline (DH), or, without
/// an answer, once the callee's engine speaks plus `engineDataGrace`, or after `answerWait` (DH).
/// Callee: answers an offer that comes before it starts its engine with an accept (hybrid); starts with the DH key when
/// the caller's engine speaks first or after `offerWait`; a later offer gets a decline.
/// Strict (the peer has made a hybrid call with us before): no DH start at all; without the hybrid by `strictWait`, the
/// call fails. Within any call, once the hybrid is agreed nothing falls back to DH.
public final class TelenokCallPQGate {
    public enum Role: Equatable {
        case caller
        case callee
    }

    public let role: Role
    public let strict: Bool
    private let callId: Int64
    private let dhKey: Data
    private let kem: TelenokKEM
    private let timings: TelenokCallPQTimings
    private let outgoingKey: SymmetricKey
    private let incomingKey: SymmetricKey

    private var privateKey: Data?
    private var publicKey: Data?
    private var startedAt: Double?
    private var graceDeadline: Double?
    private var pendingEngineData: [Data] = []
    private var didAnswerLateOffer = false

    public private(set) var outcome: TelenokCallPQOutcome?

    public init(role: Role, callId: Int64, dhKey: Data, kem: TelenokKEM, strict: Bool, timings: TelenokCallPQTimings = TelenokCallPQTimings()) {
        self.role = role
        self.callId = callId
        self.dhKey = dhKey
        self.kem = kem
        self.strict = strict
        self.timings = timings
        let toCallee = TelenokCallPQKeys.signalKey(dhKey: dhKey, callId: callId, direction: .callerToCallee)
        let toCaller = TelenokCallPQKeys.signalKey(dhKey: dhKey, callId: callId, direction: .calleeToCaller)
        switch role {
        case .caller:
            self.outgoingKey = toCallee
            self.incomingKey = toCaller
        case .callee:
            self.outgoingKey = toCaller
            self.incomingKey = toCallee
        }
    }

    /// The gate on this device: nil below iOS 26 (no ML-KEM), where the call stays as in Telegram.
    public static func system(role: Role, callId: Int64, dhKey: Data, strict: Bool) -> TelenokCallPQGate? {
        guard dhKey.count == 256, let kem = TelenokPQCrypto.systemKEM() else {
            return nil
        }
        return TelenokCallPQGate(role: role, callId: callId, dhKey: dhKey, kem: kem, strict: strict)
    }

    /// When `tick` must run next; nil once decided.
    public var deadline: Double? {
        guard self.outcome == nil, let startedAt = self.startedAt else {
            return nil
        }
        let cap: Double
        if self.strict {
            cap = startedAt + self.timings.strictWait
        } else {
            switch self.role {
            case .caller:
                cap = startedAt + self.timings.answerWait
            case .callee:
                cap = startedAt + self.timings.offerWait
            }
        }
        if let graceDeadline = self.graceDeadline {
            return min(cap, graceDeadline)
        }
        return cap
    }

    /// The call's DH key is known: the caller sends its offer, the callee starts waiting for one.
    public func start(now: Double) -> [TelenokCallPQAction] {
        guard self.startedAt == nil else {
            return []
        }
        self.startedAt = now
        guard self.role == .caller else {
            if !self.strict && !self.pendingEngineData.isEmpty {
                return self.resolve(.classical(.peerEngineFirst))
            }
            return []
        }
        do {
            let (privateKey, publicKey) = try self.kem.generate()
            self.privateKey = privateKey
            self.publicKey = publicKey
            let frame = try TelenokCallPQFrame.offer(publicKey: publicKey).seal(key: self.outgoingKey)
            if !self.strict && !self.pendingEngineData.isEmpty {
                self.graceDeadline = now + self.timings.engineDataGrace
            }
            return [.send(frame)]
        } catch {
            return self.resolve(self.strict ? .failed("offer: \(error)") : .classical(.timeout))
        }
    }

    /// One piece of the peer's signaling data, as it arrived.
    public func receive(_ data: Data, now: Double) -> [TelenokCallPQAction] {
        guard TelenokCallPQFrame.hasHeader(data) else {
            return self.receiveEngineData(data, now: now)
        }
        guard let frame = TelenokCallPQFrame.open(data, key: self.incomingKey) else {
            // Not ours to read (another call, a forgery): never the engine's either.
            return []
        }
        switch self.role {
        case .caller:
            return self.callerReceives(frame)
        case .callee:
            return self.calleeReceives(frame)
        }
    }

    public func tick(now: Double) -> [TelenokCallPQAction] {
        guard let deadline = self.deadline, now >= deadline else {
            return []
        }
        if self.strict {
            return self.resolve(.failed("no post-quantum answer from a peer that had one before"))
        }
        if let graceDeadline = self.graceDeadline, now >= graceDeadline {
            return self.resolve(.classical(.peerEngineFirst))
        }
        return self.resolve(.classical(.timeout))
    }

    private func receiveEngineData(_ data: Data, now: Double) -> [TelenokCallPQAction] {
        if self.outcome != nil {
            if case .failed? = self.outcome {
                return []
            }
            return [.deliverToEngine(data)]
        }
        self.pendingEngineData.append(data)
        if self.strict || self.startedAt == nil {
            return []
        }
        switch self.role {
        case .callee:
            // A Telenok caller starts its engine only after our answer: this caller runs the DH key.
            return self.resolve(.classical(.peerEngineFirst))
        case .caller:
            if self.graceDeadline == nil {
                self.graceDeadline = now + self.timings.engineDataGrace
            }
            return []
        }
    }

    private func callerReceives(_ frame: TelenokCallPQFrame) -> [TelenokCallPQAction] {
        switch frame {
        case .offer:
            return []
        case let .accept(ciphertext):
            switch self.outcome {
            case .none:
                guard let privateKey = self.privateKey, let publicKey = self.publicKey else {
                    return []
                }
                do {
                    let sharedSecret = try self.kem.decapsulate(privateKey: privateKey, ciphertext: ciphertext)
                    let key = TelenokCallPQKeys.hybridKey(dhKey: self.dhKey, sharedSecret: sharedSecret, callId: self.callId, publicKey: publicKey, ciphertext: ciphertext)
                    return self.resolve(.hybrid(key: key, visualSeed: TelenokCallPQKeys.visualSeed(hybridKey: key)))
                } catch {
                    return self.resolve(.failed("decapsulate: \(error)"))
                }
            case .classical?:
                return [.abort("the callee answered after the engine started with the DH key")]
            case .hybrid?, .failed?:
                return []
            }
        case .decline:
            guard self.outcome == nil else {
                return []
            }
            return self.resolve(self.strict ? .failed("declined by a peer that had post-quantum before") : .classical(.declined))
        }
    }

    private func calleeReceives(_ frame: TelenokCallPQFrame) -> [TelenokCallPQAction] {
        guard case let .offer(publicKey) = frame else {
            return []
        }
        switch self.outcome {
        case .none:
            do {
                let (sharedSecret, ciphertext) = try self.kem.encapsulate(publicKey: publicKey)
                let key = TelenokCallPQKeys.hybridKey(dhKey: self.dhKey, sharedSecret: sharedSecret, callId: self.callId, publicKey: publicKey, ciphertext: ciphertext)
                let answer = try TelenokCallPQFrame.accept(ciphertext: ciphertext).seal(key: self.outgoingKey)
                // The accept goes out before the engine starts, so it reaches the caller ahead of our engine's data.
                return [.send(answer)] + self.resolve(.hybrid(key: key, visualSeed: TelenokCallPQKeys.visualSeed(hybridKey: key)))
            } catch {
                return self.resolve(.failed("encapsulate: \(error)"))
            }
        case .classical?:
            guard !self.didAnswerLateOffer, let decline = try? TelenokCallPQFrame.decline.seal(key: self.outgoingKey) else {
                return []
            }
            self.didAnswerLateOffer = true
            return [.send(decline)]
        case .hybrid?, .failed?:
            return []
        }
    }

    private func resolve(_ outcome: TelenokCallPQOutcome) -> [TelenokCallPQAction] {
        guard self.outcome == nil else {
            return []
        }
        self.outcome = outcome
        self.privateKey = nil
        var actions: [TelenokCallPQAction] = [.resolve(outcome)]
        if case .failed = outcome {
            self.pendingEngineData.removeAll()
            return actions
        }
        actions.append(contentsOf: self.pendingEngineData.map { .deliverToEngine($0) })
        self.pendingEngineData.removeAll()
        return actions
    }
}
