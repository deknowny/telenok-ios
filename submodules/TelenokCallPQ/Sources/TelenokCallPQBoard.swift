import Foundation

/// The switch (docs/call-pq.md): ON by default since 1.0 (OD-361/OD-344 — post-quantum calls between Telenoks are
/// part of 1.0 and promised on the store page). With a stock client the call still runs on the DH key alone. An
/// explicit choice in Settings → debug menu → «Post-quantum calls» (UserDefaults `telenok.calls.pq`) wins;
/// TELENOK_CALLS_PQ=1 / =0 in the environment forces it on / off.
public enum TelenokCallPQSettings {
    public static let enabledKey = "telenok.calls.pq"

    public static var isEnabled: Bool {
        switch ProcessInfo.processInfo.environment["TELENOK_CALLS_PQ"] {
        case "1":
            return true
        case "0":
            return false
        default:
            return (UserDefaults.standard.object(forKey: enabledKey) as? Bool) ?? true
        }
    }

    public static func setEnabled(_ value: Bool) {
        UserDefaults.standard.set(value, forKey: enabledKey)
    }
}

/// Peers that have made a hybrid call with this account: with them a call never starts on the DH key alone (no
/// downgrade across calls). Kept on this device only; nothing asks a server who runs Telenok.
public struct TelenokCallPQPeers {
    private let defaults: UserDefaults
    private let key: String

    public init(defaults: UserDefaults = .standard, accountPeerId: Int64) {
        self.defaults = defaults
        self.key = "telenok.calls.pq.peers.\(accountPeerId)"
    }

    public func contains(_ peerId: Int64) -> Bool {
        return self.ids.contains(peerId)
    }

    public func insert(_ peerId: Int64) {
        var ids = self.ids
        guard !ids.contains(peerId) else {
            return
        }
        ids.insert(peerId)
        self.defaults.set(ids.sorted().map { NSNumber(value: $0) }, forKey: self.key)
    }

    private var ids: Set<Int64> {
        let values = self.defaults.array(forKey: self.key) as? [NSNumber] ?? []
        return Set(values.map { $0.int64Value })
    }
}

/// Calls that ran on the hybrid (post-quantum) key, by Telegram's call id (`messageActionPhoneCall.call_id`), so the
/// call log can say so after the call. Kept on this device only, the newest `limit` calls.
public struct TelenokCallPQHistory {
    public static let key = "telenok.calls.pq.history"
    public static let limit = 2000

    private let defaults: UserDefaults

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    public func contains(callId: Int64) -> Bool {
        return self.ids.contains(callId)
    }

    public func insert(callId: Int64) {
        var ids = self.ids
        guard !ids.contains(callId) else {
            return
        }
        ids.append(callId)
        if ids.count > TelenokCallPQHistory.limit {
            ids.removeFirst(ids.count - TelenokCallPQHistory.limit)
        }
        self.defaults.set(ids.map { NSNumber(value: $0) }, forKey: TelenokCallPQHistory.key)
    }

    /// Oldest first.
    private var ids: [Int64] {
        let values = self.defaults.array(forKey: TelenokCallPQHistory.key) as? [NSNumber] ?? []
        return values.map { $0.int64Value }
    }
}

/// The call log's word for a post-quantum call (ru/uk/be → Russian, else English, like Telenok's other own texts).
public func telenokCallPQLogLabel(languageCode: String) -> String {
    if languageCode.hasPrefix("ru") || languageCode.hasPrefix("uk") || languageCode.hasPrefix("be") {
        return "постквантовый"
    }
    return "post-quantum"
}

/// Where the call engine (TelegramVoip) and the call screen (TelegramCallsUI) meet, by call id: the screen says whether
/// the peer is a known post-quantum one, the engine says how the exchange ended.
public final class TelenokCallPQBoard {
    public enum Status: Equatable {
        case pending
        case hybrid(visualSeed: Data)
        case classical
        case failed
    }

    public static let shared = TelenokCallPQBoard()

    private let lock = NSLock()
    private var strictCalls = Set<Int64>()
    private var statuses: [Int64: Status] = [:]
    private var observers: [Int64: [Int: (Status) -> Void]] = [:]
    private var nextObserverId = 0

    public init() {
    }

    public func setStrict(callId: Int64, _ strict: Bool) {
        self.lock.lock()
        if strict {
            self.strictCalls.insert(callId)
        } else {
            self.strictCalls.remove(callId)
        }
        self.lock.unlock()
    }

    public func isStrict(callId: Int64) -> Bool {
        self.lock.lock()
        defer {
            self.lock.unlock()
        }
        return self.strictCalls.contains(callId)
    }

    public func status(callId: Int64) -> Status? {
        self.lock.lock()
        defer {
            self.lock.unlock()
        }
        return self.statuses[callId]
    }

    public func update(callId: Int64, status: Status) {
        self.lock.lock()
        self.statuses[callId] = status
        let observers = Array((self.observers[callId] ?? [:]).values)
        self.lock.unlock()
        for observer in observers {
            observer(status)
        }
    }

    /// `f` gets the current status at once (if any) and every later one, on the updating thread.
    public func observe(callId: Int64, _ f: @escaping (Status) -> Void) -> () -> Void {
        self.lock.lock()
        let id = self.nextObserverId
        self.nextObserverId += 1
        self.observers[callId, default: [:]][id] = f
        let current = self.statuses[callId]
        self.lock.unlock()
        if let current {
            f(current)
        }
        return { [weak self] in
            guard let self else {
                return
            }
            self.lock.lock()
            self.observers[callId]?[id] = nil
            if self.observers[callId]?.isEmpty == true {
                self.observers[callId] = nil
            }
            self.lock.unlock()
        }
    }

    /// The call is over: forget it.
    public func remove(callId: Int64) {
        self.lock.lock()
        self.statuses[callId] = nil
        self.strictCalls.remove(callId)
        self.lock.unlock()
    }
}
