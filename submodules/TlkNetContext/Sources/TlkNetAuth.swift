import Foundation

/// How a key action ended (`MTDatacenterAuthAction`'s completion with its `bindError`).
public enum TlkAuthActionResult: Equatable, Sendable {
    case success
    case failure
    /// The server no longer knows the permanent key (bind answered `400 ENCRYPTED_MESSAGE_INVALID`): no retry
    /// can succeed, so the coordinator does not schedule one; waiters ask again when they resume.
    case permanentKeyUnknown
}

/// One running piece of network work the coordinator started; `cancel` ends it without a completion.
public protocol TlkAuthAction: AnyObject {
    func cancel()
}

/// Who does the network part (mthell): makes a key, transfers an authorization, checks a key is still
/// known. The coordinator decides when, how many and what to do with the outcome — the split
/// MTContext/`MTDatacenterAuthAction` had, without MtProtoKit (OD-342, plan 1.1 step 3).
///
/// An action stores what it makes into `TlkNetState` itself (`updateAuthInfo`, `updateAuthToken`) before
/// it completes; completions may come on any queue.
public protocol TlkAuthActionFactory: AnyObject {
    func startKeyAction(datacenterId: Int, selector: TlkAuthKeySelector, isCdn: Bool, skipBind: Bool, completion: @escaping @Sendable (TlkAuthActionResult) -> Void) -> TlkAuthAction
    func startTransferAction(masterDatacenterId: Int, datacenterId: Int, authToken: Int64, completion: @escaping @Sendable (Bool) -> Void) -> TlkAuthAction
    /// `removed == true`: the server says the permanent key is gone (the account was logged out). A check that
    /// cannot decide (timeout, no network) completes with `false`.
    func startLogoutCheck(datacenterId: Int, authInfo: TlkAuthInfo, completion: @escaping @Sendable (_ removed: Bool) -> Void) -> TlkAuthAction
}

/// What the coordinator tells (the auth part of `MTContextChangeListener`); called on `TlkNetState.queue`.
public protocol TlkNetAuthListener: AnyObject {
    /// A key could not be made; after the backoff the waiters for it should ask again.
    func netAuthInfoRequestFailed(datacenterId: Int, selector: TlkAuthKeySelector)
    /// An authorization transfer failed; after the backoff the waiters for the token should ask again.
    func netAuthTokenTransferFailed(datacenterId: Int)
    /// The logout check found the permanent key unknown to the server.
    func netPermanentKeyUnknown(datacenterId: Int, authKeyId: Int64)
}

/// The coordination half of MtProtoKit's `MTContext` in Swift: one key action per datacenter and selector,
/// one transfer per datacenter, a temporary key waits for the permanent one, failures back off (1, 2, 4 … 60 s,
/// `MTRetryDelayForFailureCount`) and only then are waiters told to ask again, the logout check runs at most
/// once a minute per datacenter and its verdict counts only if the probed key is still the stored one.
///
/// Temporary keys are not refreshed ahead of expiry here: mthell makes and binds them inside its sessions
/// (`TlkAuthInfo.boundTo`), and MTContext never refreshed those either.
public final class TlkNetAuthCoordinator: TlkNetStateListener, @unchecked Sendable {
    public typealias Schedule = @Sendable (_ delay: Double, _ block: @escaping @Sendable () -> Void) -> Void

    private struct KeyActionKey: Hashable {
        var datacenterId: Int
        var selector: TlkAuthKeySelector
    }

    /// `runId` changes on every start, so a cancelled run's late completion is not taken for the next run.
    private final class KeyEntry {
        var runId = 0
        let isCdn: Bool
        let skipBind: Bool
        var action: TlkAuthAction?

        init(isCdn: Bool, skipBind: Bool) {
            self.isCdn = isCdn
            self.skipBind = skipBind
        }
    }

    private final class TransferEntry {
        var runId = 0
        var action: TlkAuthAction?
    }

    private final class WeakListener {
        weak var target: TlkNetAuthListener?

        init(target: TlkNetAuthListener) {
            self.target = target
        }
    }

    public let state: TlkNetState
    /// mthell's actions; while it is `nil` (engine not activated yet) requests wait and are started when it is set.
    public weak var factory: TlkAuthActionFactory? {
        didSet {
            self.state.perform {
                self.startWaitingActions()
            }
        }
    }
    /// The logout check is asked for at most this often per datacenter (MTContext: 60 s).
    public var logoutCheckInterval: Double = 60.0

    private let schedule: Schedule
    private let now: @Sendable () -> Double
    private var nextId = 0
    private var keyActions: [KeyActionKey: KeyEntry] = [:]
    private var keyRetryPending: Set<KeyActionKey> = []
    private var keyFailureCounts: [KeyActionKey: Int] = [:]
    private var transferActions: [Int: TransferEntry] = [:]
    private var transferRequests: [Int: (master: Int, token: Int64)] = [:]
    private var transferRetryPending: Set<Int> = []
    private var transferFailureCounts: [Int: Int] = [:]
    private var logoutChecks: [Int: TlkAuthAction] = [:]
    private var logoutCheckTimestamps: [Int: Double] = [:]
    private var listeners: [WeakListener] = []

    public init(state: TlkNetState, now: @escaping @Sendable () -> Double = { Date().timeIntervalSince1970 }, schedule: Schedule? = nil) {
        self.state = state
        self.now = now
        let queue = state.queue
        self.schedule = schedule ?? { delay, block in
            queue.asyncAfter(deadline: .now() + delay, execute: block)
        }
        state.addListener(self)
    }

    /// `MTRetryDelayForFailureCount`: 0 for none, then 1, 2, 4 … capped at 60 s.
    public static func retryDelay(failureCount: Int) -> Double {
        if failureCount <= 0 {
            return 0.0
        }
        return min(60.0, pow(2.0, Double(min(failureCount - 1, 6))))
    }

    public func addListener(_ listener: TlkNetAuthListener) {
        self.state.perform {
            self.listeners.removeAll(where: { $0.target == nil })
            if !self.listeners.contains(where: { $0.target === listener }) {
                self.listeners.append(WeakListener(target: listener))
            }
        }
    }

    public func removeListener(_ listener: TlkNetAuthListener) {
        self.state.perform {
            self.listeners.removeAll(where: { $0.target == nil || $0.target === listener })
        }
    }

    private func notify(_ f: (TlkNetAuthListener) -> Void) {
        for listener in self.listeners.compactMap({ $0.target }) {
            f(listener)
        }
    }

    private func makeId() -> Int {
        self.nextId += 1
        return self.nextId
    }

    // MARK: - Keys

    /// `authInfoForDatacenterWithIdRequired:isCdn:selector:allowUnboundEphemeralKeys:`. Nothing happens while an
    /// action for this datacenter and selector runs or its backoff has not passed.
    public func authInfoRequired(datacenterId: Int, isCdn: Bool, selector: TlkAuthKeySelector, allowUnboundEphemeralKeys: Bool) {
        self.state.perform {
            let key = KeyActionKey(datacenterId: datacenterId, selector: selector)
            if self.keyActions[key] != nil || self.keyRetryPending.contains(key) {
                return
            }
            let entry = KeyEntry(isCdn: isCdn, skipBind: allowUnboundEphemeralKeys)
            self.keyActions[key] = entry
            if selector != .persistent && !allowUnboundEphemeralKeys && self.state.authInfo(datacenterId: datacenterId, selector: .persistent) == nil {
                // Waits for the permanent key: started from `netStateAuthInfoUpdated` when it appears.
                self.authInfoRequired(datacenterId: datacenterId, isCdn: false, selector: .persistent, allowUnboundEphemeralKeys: false)
            } else {
                self.startKeyAction(key, entry)
            }
        }
    }

    private func startKeyAction(_ key: KeyActionKey, _ entry: KeyEntry) {
        guard entry.action == nil, let factory = self.factory else {
            return
        }
        let id = self.makeId()
        entry.runId = id
        entry.action = factory.startKeyAction(datacenterId: key.datacenterId, selector: key.selector, isCdn: entry.isCdn, skipBind: entry.skipBind, completion: { [weak self] result in
            guard let self = self else {
                return
            }
            self.state.perform {
                self.keyActionFinished(key, id: id, result: result)
            }
        })
    }

    private func keyActionFinished(_ key: KeyActionKey, id: Int, result: TlkAuthActionResult) {
        guard let entry = self.keyActions[key], entry.runId == id else {
            return
        }
        self.keyActions.removeValue(forKey: key)
        switch result {
        case .success:
            self.keyFailureCounts.removeValue(forKey: key)
        case .permanentKeyUnknown:
            break
        case .failure:
            let failureCount = (self.keyFailureCounts[key] ?? 0) + 1
            self.keyFailureCounts[key] = failureCount
            self.keyRetryPending.insert(key)
            self.schedule(TlkNetAuthCoordinator.retryDelay(failureCount: failureCount)) { [weak self] in
                guard let self = self else {
                    return
                }
                self.state.perform {
                    self.keyRetryPending.remove(key)
                    self.notify { $0.netAuthInfoRequestFailed(datacenterId: key.datacenterId, selector: key.selector) }
                }
            }
        }
    }

    /// The permanent key appeared: the temporary-key actions that waited for it start.
    public func netStateAuthInfoUpdated(datacenterId: Int, authInfo: TlkAuthInfo?, selector: TlkAuthKeySelector) {
        guard selector == .persistent, authInfo != nil else {
            return
        }
        for (key, entry) in self.keyActions where key.datacenterId == datacenterId && key.selector != .persistent {
            self.startKeyAction(key, entry)
        }
    }

    // MARK: - Authorization transfer

    /// `authTokenForDatacenterWithIdRequired:authToken:masterDatacenterId:`.
    public func authTokenRequired(datacenterId: Int, authToken: Int64?, masterDatacenterId: Int) {
        guard let authToken = authToken, masterDatacenterId != datacenterId else {
            return
        }
        self.state.perform {
            if self.transferActions[datacenterId] != nil || self.transferRetryPending.contains(datacenterId) {
                return
            }
            let entry = TransferEntry()
            self.transferActions[datacenterId] = entry
            self.transferRequests[datacenterId] = (masterDatacenterId, authToken)
            self.startTransferAction(datacenterId, entry)
        }
    }

    private func startTransferAction(_ datacenterId: Int, _ entry: TransferEntry) {
        guard entry.action == nil, let factory = self.factory, let request = self.transferRequests[datacenterId] else {
            return
        }
        let id = self.makeId()
        entry.runId = id
        entry.action = factory.startTransferAction(masterDatacenterId: request.master, datacenterId: datacenterId, authToken: request.token, completion: { [weak self] success in
            guard let self = self else {
                return
            }
            self.state.perform {
                self.transferActionFinished(datacenterId, id: id, success: success)
            }
        })
    }

    private func transferActionFinished(_ datacenterId: Int, id: Int, success: Bool) {
        guard let entry = self.transferActions[datacenterId], entry.runId == id else {
            return
        }
        self.transferActions.removeValue(forKey: datacenterId)
        self.transferRequests.removeValue(forKey: datacenterId)
        if success {
            self.transferFailureCounts.removeValue(forKey: datacenterId)
            return
        }
        let failureCount = (self.transferFailureCounts[datacenterId] ?? 0) + 1
        self.transferFailureCounts[datacenterId] = failureCount
        self.transferRetryPending.insert(datacenterId)
        self.schedule(TlkNetAuthCoordinator.retryDelay(failureCount: failureCount)) { [weak self] in
            guard let self = self else {
                return
            }
            self.state.perform {
                self.transferRetryPending.remove(datacenterId)
                self.notify { $0.netAuthTokenTransferFailed(datacenterId: datacenterId) }
            }
        }
    }

    /// `removeAllAuthTokens`: running transfers end, their results are not wanted.
    public func cancelAllTransfers() {
        self.state.perform {
            for entry in self.transferActions.values {
                entry.action?.cancel()
            }
            self.transferActions.removeAll()
            self.transferRequests.removeAll()
        }
    }

    // MARK: - Logout check

    /// `checkIfLoggedOut:`: asks the server whether it still knows the permanent key, at most once per
    /// `logoutCheckInterval`. A «removed» verdict for a key that was replaced meanwhile is ignored.
    public func checkIfLoggedOut(datacenterId: Int) {
        self.state.perform { [self] in
            guard let authInfo = self.state.authInfo(datacenterId: datacenterId, selector: .persistent), let factory = self.factory else {
                return
            }
            let timestamp = self.now()
            if let last = self.logoutCheckTimestamps[datacenterId], last + self.logoutCheckInterval >= timestamp {
                return
            }
            self.logoutCheckTimestamps[datacenterId] = timestamp
            self.logoutChecks[datacenterId]?.cancel()
            let probedAuthKeyId = authInfo.authKeyId
            self.logoutChecks[datacenterId] = factory.startLogoutCheck(datacenterId: datacenterId, authInfo: authInfo, completion: { [weak self] removed in
                guard let self = self, removed else {
                    return
                }
                self.state.perform {
                    guard self.state.authInfo(datacenterId: datacenterId, selector: .persistent)?.authKeyId == probedAuthKeyId else {
                        return
                    }
                    self.notify { $0.netPermanentKeyUnknown(datacenterId: datacenterId, authKeyId: probedAuthKeyId) }
                }
            })
        }
    }

    // MARK: - Engine

    /// The factory went away or changed: every running action ends without a verdict and is asked for again
    /// (as MTContext did when the engine's actions were uninstalled), started by the next factory.
    public func abandonRunningActions() {
        self.state.perform {
            for entry in self.keyActions.values {
                entry.action?.cancel()
                entry.action = nil
            }
            for entry in self.transferActions.values {
                entry.action?.cancel()
                entry.action = nil
            }
            for check in self.logoutChecks.values {
                check.cancel()
            }
            self.logoutChecks.removeAll()
            self.startWaitingActions()
        }
    }

    private func startWaitingActions() {
        for (key, entry) in self.keyActions {
            if key.selector == .persistent || entry.skipBind || self.state.authInfo(datacenterId: key.datacenterId, selector: .persistent) != nil {
                self.startKeyAction(key, entry)
            }
        }
        for (datacenterId, entry) in self.transferActions {
            self.startTransferAction(datacenterId, entry)
        }
    }

    /// The datacenter ids with a key action waiting or running (tests, diagnostics).
    public func pendingKeyActions() -> [(datacenterId: Int, selector: TlkAuthKeySelector)] {
        return self.state.performSync {
            return self.keyActions.keys.map { ($0.datacenterId, $0.selector) }
        }
    }
}
