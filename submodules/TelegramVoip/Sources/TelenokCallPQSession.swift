import Foundation
import TlkReactive
import TlkKernel
import TelenokCallPQ

/// Telenok: the post-quantum step of a call (docs/call-pq.md), between Telegram's DH handshake and the engine start.
/// Runs a `TelenokCallPQGate` on the call's queue: sends its frames as call signaling data, feeds it the peer's
/// signaling data and the clock, holds the engine data the gate releases until the engine exists, and tells the
/// call screen how it ended (`TelenokCallPQBoard`). Everything here runs on `queue`.
final class TelenokCallPQSession {
    enum Decision {
        /// Start the engine with this key: the hybrid one, or the DH key.
        case key(Data)
        /// End the call (no downgrade).
        case fail(String)
    }

    private let queue: Tafomefe
    private let gate: TelenokCallPQGate
    private let callId: Int64
    private let dhKey: Data
    private let send: (Data) -> Void
    private let decisionPromise = Promise<Decision>()
    private var timer: TlkReactive.Timer?
    private var engine: ((Data) -> Void)?
    private var pendingEngineData: [Data] = []

    /// The peer runs the hybrid key while our engine already runs the DH key: the call cannot work.
    var onAbort: ((String) -> Void)?

    var decision: Ludadet<Decision, Vudakuf> {
        return self.decisionPromise.get() |> take(1)
    }

    /// Nil when the switch is off or below iOS 26: the call then runs exactly as in Telegram.
    static func make(callId: Int64, dhKey: Data, isOutgoing: Bool, queue: Tafomefe, send: @escaping (Data) -> Void) -> TelenokCallPQSession? {
        guard TelenokCallPQSettings.isEnabled else {
            return nil
        }
        let strict = TelenokCallPQBoard.shared.isStrict(callId: callId)
        guard let gate = TelenokCallPQGate.system(role: isOutgoing ? .caller : .callee, callId: callId, dhKey: dhKey, strict: strict) else {
            log("call \(callId): no ML-KEM on this OS, DH only")
            return nil
        }
        return TelenokCallPQSession(queue: queue, gate: gate, callId: callId, dhKey: dhKey, send: send)
    }

    private init(queue: Tafomefe, gate: TelenokCallPQGate, callId: Int64, dhKey: Data, send: @escaping (Data) -> Void) {
        self.queue = queue
        self.gate = gate
        self.callId = callId
        self.dhKey = dhKey
        self.send = send
    }

    static func log(_ text: String) {
        Logger.shared.log("TelenokCallPQ", text)
    }

    func start() {
        TelenokCallPQBoard.shared.update(callId: self.callId, status: .pending)
        Self.log("call \(self.callId): \(self.gate.role == .caller ? "offering" : "waiting for an offer")\(self.gate.strict ? " (known peer, strict)" : "")")
        self.apply(self.gate.start(now: Self.now()))
    }

    func receive(_ dataList: [Data]) {
        for data in dataList {
            self.apply(self.gate.receive(data, now: Self.now()))
        }
    }

    /// The engine exists: hand it what the gate has released so far, in order, and everything after.
    func attachEngine(_ deliver: @escaping (Data) -> Void) {
        self.engine = deliver
        let pending = self.pendingEngineData
        self.pendingEngineData.removeAll()
        for data in pending {
            deliver(data)
        }
    }

    func stop() {
        self.timer?.invalidate()
        self.timer = nil
    }

    private static func now() -> Double {
        return CFAbsoluteTimeGetCurrent()
    }

    private func apply(_ actions: [TelenokCallPQAction]) {
        for action in actions {
            switch action {
            case let .send(data):
                self.send(data)
            case let .resolve(outcome):
                self.resolved(outcome)
            case let .deliverToEngine(data):
                if let engine = self.engine {
                    engine(data)
                } else {
                    self.pendingEngineData.append(data)
                }
            case let .abort(reason):
                Self.log("call \(self.callId): abort, \(reason)")
                TelenokCallPQBoard.shared.update(callId: self.callId, status: .failed)
                self.onAbort?(reason)
            }
        }
        self.scheduleTick()
    }

    private func resolved(_ outcome: TelenokCallPQOutcome) {
        switch outcome {
        case let .hybrid(key, visualSeed):
            Self.log("call \(self.callId): hybrid key (DH + ML-KEM-768)")
            TelenokCallPQBoard.shared.update(callId: self.callId, status: .hybrid(visualSeed: visualSeed))
            self.decisionPromise.set(.single(.key(key)))
        case let .classical(reason):
            Self.log("call \(self.callId): DH key only, \(reason.rawValue)")
            TelenokCallPQBoard.shared.update(callId: self.callId, status: .classical)
            self.decisionPromise.set(.single(.key(self.dhKey)))
        case let .failed(reason):
            Self.log("call \(self.callId): failed, \(reason)")
            TelenokCallPQBoard.shared.update(callId: self.callId, status: .failed)
            self.decisionPromise.set(.single(.fail(reason)))
        }
    }

    private func scheduleTick() {
        self.timer?.invalidate()
        self.timer = nil
        guard let deadline = self.gate.deadline else {
            return
        }
        let timer = TlkReactive.Timer(timeout: max(0.0, deadline - Self.now()) + 0.01, repeat: false, completion: { [weak self] in
            guard let self else {
                return
            }
            self.timer = nil
            self.apply(self.gate.tick(now: Self.now()))
        }, queue: self.queue)
        self.timer = timer
        timer.start()
    }
}
