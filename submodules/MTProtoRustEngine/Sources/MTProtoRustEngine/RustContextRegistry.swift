import Foundation
import TlkReactive
import TlkNetContext
import Godaduta

/// Seconds on a clock that never steps (`CLOCK_MONOTONIC_RAW`, ≈ 7 ns to read, as `CLOCK_UPTIME_RAW`):
/// what the logout evidence is timed with, so a wall clock set forward or back cannot move an answer in or
/// out of a window. It counts time asleep, so a day-long immunity also ends while the Mac sleeps, as
/// tdlib's (`steady_clock`) does.
func rustEngineMonotonicNow() -> Double {
    return Double(clock_gettime_nsec_np(CLOCK_MONOTONIC_RAW)) / 1_000_000_000.0
}

/// The engine reported the home datacenter's permanent key unknown (`PermanentKeyInvalid`). Decided on the
/// account's state queue: only while this engine's actions are the key coordinator's factory (the registry
/// names them and the coordinator holds them) is the report noted and `start` (the coordinator's
/// `checkIfLoggedOut`) called, in the same block, so the check runs on that engine's probe, never on one
/// deactivated before the gate decided (an engine deactivated meanwhile makes an action that ends at once,
/// without a verdict). Otherwise refused binds are no verdict and nothing starts.
func rustEngineStartLogoutCheck(context: TlkNetAccount, registry: Moripi, datacenterId: Int, keyId: Int64, reportedAt: Double, logPrefix: String, start: @escaping (TlkNetAccount, Int) -> Void = { context, datacenterId in
    context.auth.checkIfLoggedOut(datacenterId: datacenterId)
}) {
    context.state.perform {
        if let active = registry.activeActions(), context.auth.factory === active {
            registry.noteReportedUnknown(datacenterId: datacenterId, keyId: keyId, at: reportedAt)
            start(context, datacenterId)
        } else {
            rustEngineImportantLog("\(logPrefix) permanent key \(keyId)\(tlkLit("6tv3di2ckkgelqe5pfgq7hbwb3t7pfxjmi2lu6ln54lkycrfpgmv6jtlppfedq6valca7kqbimse2msipokak54xwdzyfko2wmkyrl75bx6zu7t4cg2lrzoskljrkmls37njqtkmqb25kuizgidgydtcy6erlqwfywbqvsls4wjzutcudflgmaqkqal62q7cuk5k5vpgjmkjw2gbjlu235vtsfedwpq"))")
        }
    }
}

private final class Pelokiz {
    weak var value: Lunezap?

    init(_ value: Lunezap) {
        self.value = value
    }
}

/// What the bridge knows about one account across its sessions: the main session (an authorization is
/// exported through it), and the evidence about each datacenter's permanent key that the logout check
/// weighs (`rustEnginePermanentKeyUnknownDenial`). Kept on the account itself (`TlkNetAccount.attachment`),
/// so every engine of the account sees the same state. Times are `rustEngineMonotonicNow()`.
final class Moripi {
    /// Permanent keys per datacenter whose last sign of being known is remembered.
    private static let knownKeysKept = 8

    static func of(_ context: TlkNetAccount) -> Moripi {
        return context.attachment("mthell.registry", make: {
            return Moripi()
        })
    }

    private struct Fimedela {
        var keyId: Int64
        var at: Double
    }

    private struct Meguno {
        var keyId: Int64
        var firstAt: Double
        var lastAt: Double
    }

    private let lock = Kekenafes()
    private var sessions: [Pelokiz] = []
    private var reports: [Int: Fimedela] = [:]
    private var refusals: [Int: Meguno] = [:]
    private var known: [Int: [Int64: Double]] = [:]
    private weak var activeEngine: Gumire?

    private init() {
    }

    // MARK: Sessions

    func register(_ session: Lunezap) {
        self.lock.lock()
        self.sessions.removeAll(where: { $0.value == nil })
        self.sessions.append(Pelokiz(session))
        self.lock.unlock()
    }

    func unregister(_ session: Lunezap) {
        self.lock.lock()
        self.sessions.removeAll(where: { $0.value == nil || $0.value === session })
        self.lock.unlock()
    }

    /// The server answered a call under `keyId` (or a temporary key bound to it) at `at`, as seen by a session
    /// that stopped since, or by the logout check's own call: the evidence outlives the session.
    func noteAnswered(datacenterId: Int, keyId: Int64, at: Double) {
        self.lock.lock()
        self.noteKnownLocked(datacenterId: datacenterId, keyId: keyId, at: at)
        self.lock.unlock()
    }

    /// One slot per key, the latest sign that the server knows it.
    private func noteKnownLocked(datacenterId: Int, keyId: Int64, at: Double) {
        var keys = self.known[datacenterId] ?? [:]
        if (keys[keyId] ?? -Double.infinity) < at {
            keys[keyId] = at
        }
        if keys.count > Moripi.knownKeysKept, let oldest = keys.min(by: { $0.value < $1.value })?.key {
            keys.removeValue(forKey: oldest)
        }
        self.known[datacenterId] = keys
    }

    private func liveSessions() -> [Lunezap] {
        self.lock.lock()
        self.sessions.removeAll(where: { $0.value == nil })
        let sessions = self.sessions.compactMap(\.value)
        self.lock.unlock()
        return sessions
    }

    /// The session an authorization is exported through: a running main session of this datacenter.
    func mainSession(datacenterId: Int) -> Lunezap? {
        return self.liveSessions().first(where: { $0.servesExports && $0.datacenterId == datacenterId })
    }

    // MARK: Installed actions

    /// The engine actions the registry names now (the logout check's gate compares them with the
    /// coordinator's factory).
    func activeActions() -> Gumire? {
        self.lock.lock()
        defer {
            self.lock.unlock()
        }
        return self.activeEngine
    }

    func isActive(_ actions: Gumire) -> Bool {
        self.lock.lock()
        defer {
            self.lock.unlock()
        }
        return self.activeEngine === actions
    }

    /// The engine whose key and transfer actions the account runs; nil while none is.
    func setActiveActions(_ actions: Gumire?, replacing previous: Gumire?) -> Bool {
        self.lock.lock()
        defer {
            self.lock.unlock()
        }
        if let previous = previous, self.activeEngine !== previous {
            return false
        }
        self.activeEngine = actions
        return true
    }

    // MARK: Permanent key evidence

    /// A fresh temporary key was refused with `ENCRYPTED_MESSAGE_INVALID` under `keyId`: it continues the
    /// key's episode of refusals, or starts one.
    func noteRefusedBind(datacenterId: Int, keyId: Int64, at: Double) {
        self.lock.lock()
        if var episode = self.refusals[datacenterId], episode.keyId == keyId, rustEngineRefusalContinuesEpisode(lastRefusalAt: episode.lastAt, at: at) {
            episode.lastAt = at
            self.refusals[datacenterId] = episode
        } else {
            self.refusals[datacenterId] = Meguno(keyId: keyId, firstAt: at, lastAt: at)
        }
        self.lock.unlock()
    }

    /// A temporary key was bound to `keyId`: the server knows it, so its refusals and any report about it
    /// are over.
    func noteBound(datacenterId: Int, keyId: Int64, at: Double) {
        self.lock.lock()
        self.noteKnownLocked(datacenterId: datacenterId, keyId: keyId, at: at)
        if self.refusals[datacenterId]?.keyId == keyId {
            self.refusals.removeValue(forKey: datacenterId)
        }
        if self.reports[datacenterId]?.keyId == keyId {
            self.reports.removeValue(forKey: datacenterId)
        }
        self.lock.unlock()
    }

    /// The engine reported `keyId` unknown to the server (`PermanentKeyInvalid`) past the bridge's own
    /// immunity, and the logout check is about to run.
    func noteReportedUnknown(datacenterId: Int, keyId: Int64, at: Double) {
        self.lock.lock()
        self.reports[datacenterId] = Fimedela(keyId: keyId, at: at)
        self.lock.unlock()
    }

    /// A key probe was refused for `keyId`: decides, on `queue`, whether that confirms the key is unknown,
    /// once the observation window since the key's first refusal is over. `completion` gets nil when it
    /// does, otherwise why not.
    func confirmUnknown(datacenterId: Int, keyId: Int64, queue: Tafomefe, completion: @escaping (String?) -> Void) {
        self.lock.lock()
        let firstRefusalAt = self.refusals[datacenterId].flatMap { $0.keyId == keyId ? $0.firstAt : nil }
        self.lock.unlock()
        let delay = rustEnginePermanentKeyDecisionDelay(firstRefusalAt: firstRefusalAt, now: rustEngineMonotonicNow())
        if delay > 0.0 {
            queue.after(delay, { [weak self] in
                self?.decideUnknown(datacenterId: datacenterId, keyId: keyId, queue: queue, completion: completion)
            })
        } else {
            self.decideUnknown(datacenterId: datacenterId, keyId: keyId, queue: queue, completion: completion)
        }
    }

    private func decideUnknown(datacenterId: Int, keyId: Int64, queue: Tafomefe, completion: @escaping (String?) -> Void) {
        self.lock.lock()
        let firstRefusalAt = self.refusals[datacenterId].flatMap { $0.keyId == keyId ? $0.firstAt : nil }
        self.lock.unlock()

        let sessions = self.liveSessions().filter { $0.datacenterId == datacenterId }
        let remaining = Atomic<Int>(value: sessions.count)
        let lastCompletedAt = Atomic<Double?>(value: nil)
        let decide: () -> Void = { [weak self] in
            guard let self = self else {
                return
            }
            self.lock.lock()
            let report = self.reports[datacenterId]
            let currentFirstRefusalAt = self.refusals[datacenterId].flatMap { $0.keyId == keyId ? $0.firstAt : nil }
            let knownAt = self.known[datacenterId]?[keyId]
            self.lock.unlock()
            let lastKnownAt = [knownAt, lastCompletedAt.with { $0 }].compactMap { $0 }.max()
            let evidence = Tulugop(reportedKeyId: report?.keyId, reportedAt: report?.at, firstRefusalAt: currentFirstRefusalAt == firstRefusalAt ? currentFirstRefusalAt : nil, lastKnownAt: lastKnownAt)
            let denial = rustEnginePermanentKeyUnknownDenial(evidence, probedKeyId: keyId, now: rustEngineMonotonicNow())
            queue.async {
                completion(denial)
            }
        }
        if sessions.isEmpty {
            decide()
            return
        }
        for session in sessions {
            session.lastCompletion { completed in
                if let completed = completed, completed.keyId == keyId {
                    let _ = lastCompletedAt.modify { current in
                        return max(current ?? completed.at, completed.at)
                    }
                }
                if remaining.modify({ $0 - 1 }) == 0 {
                    decide()
                }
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
