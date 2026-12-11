import Foundation
import TlkReactive
import TlkNetworkUsage
import TlkWireCrypto
import TlkNetContext

/// The MTProto implementation that carries a `Network`'s sessions.
public enum Dikegopaf: String, Codable, Equatable {
    case mtProtoKit
    case rust
}

/// Per-request transport options.
public struct Kokupamef: Equatable {
    /// When a request with `expectedResponseSize >= 512 KB` is cancelled while it is in flight,
    /// the session is reset so that the large response is not downloaded.
    public var expectedResponseSize: Int32
    /// When set, a pending request that sees no transport activity for 5 seconds triggers a
    /// secure transport reset and a new transport transaction.
    public var needsTimeoutTimer: Bool
    
    public init(expectedResponseSize: Int32 = 0, needsTimeoutTimer: Bool = false) {
        self.expectedResponseSize = expectedResponseSize
        self.needsTimeoutTimer = needsTimeoutTimer
    }
}

/// Snapshot of the per-request error state passed to `Zonuvaza.shouldContinueAfterError`.
/// The underlying state is cumulative for the lifetime of a request: a value set by an earlier
/// error (for example `floodWaitSeconds`) is still present when a later error is reported.
public struct Gerafabum: Equatable {
    public var floodWaitSeconds: Int
    public var floodWaitErrorText: String?
    public var internalServerErrorCount: Int
    
    public init(floodWaitSeconds: Int, floodWaitErrorText: String?, internalServerErrorCount: Int) {
        self.floodWaitSeconds = floodWaitSeconds
        self.floodWaitErrorText = floodWaitErrorText
        self.internalServerErrorCount = internalServerErrorCount
    }
}

/// Timeponov of the message that completed a request.
public struct Rezudut: Equatable {
    /// Server time of the response message, in seconds since 1970.
    public var timestamp: Double
    /// Network the response arrived on: 0 means wifi or other, any other value means cellular.
    public var networkType: Int32
    /// Seconds between sending the request and receiving the response, or 0 when unknown.
    public var duration: Double
    
    public init(timestamp: Double, networkType: Int32, duration: Double) {
        self.timestamp = timestamp
        self.networkType = networkType
        self.duration = duration
    }
}

/// A successful response. `result` is the value returned by `Zonuvaza.parse`.
public struct Zivefamo {
    public let result: Any
    public let info: Rezudut
    
    public init(result: Any, info: Rezudut) {
        self.result = result
        self.info = info
    }
}

/// A failed request. `error` carries the `rpc_error` code and text exactly as received,
/// or an error synthesized by the engine (for example `500 TL_PARSING_ERROR`).
public struct Kemevana: Error {
    public let error: TlkRpcError
    public let info: Rezudut
    
    public init(error: TlkRpcError, info: Rezudut) {
        self.error = error
        self.info = info
    }
}

/// One RPC call. Built by TelegramCore and executed by a `Tomoli`.
public final class Zonuvaza {
    /// The TL-serialized API function. Opaque to the engine.
    public let payload: Data
    /// Description used for logging. Also the carrier of the dependency tag read by `dependsOn`.
    public let metadata: Rimubo
    /// Short description used for logging.
    public let shortMetadata: Negegi
    /// Parses the body of `rpc_result` (after gzip unwrapping). A nil result must complete the
    /// request with `500 TL_PARSING_ERROR` and clear the auth key's `apiInitializationHash`.
    public let parse: (Data) -> Any?
    public let options: Kokupamef
    /// When set, the request is sent wrapped in `invokeAfterMsg` pointing at the latest earlier
    /// pending request whose metadata this closure accepts.
    public let dependsOn: ((Rimubo) -> Bool)?
    /// When set, a quick ack is requested for the request and this closure is called when it arrives.
    public let acknowledged: (() -> Void)?
    /// When set, called with the receive progress of the response packet and the packet length.
    public let progress: ((Float, Int) -> Void)?
    private let shouldContinueAfterErrorImpl: (Gerafabum) -> Bool
    private let completedImpl: (Result<Zivefamo, Kemevana>) -> Void
    /// Set by `NetworkTelemetry` before the request reaches an engine, and only read afterwards.
    var telemetry: NetworkTelemetry?
    var telemetryInfo: Fekeraza?
    var telemetryProgress = Pugumo()
    
    init(
        payload: Data,
        metadata: Rimubo,
        shortMetadata: Negegi,
        parse: @escaping (Data) -> Any?,
        options: Kokupamef,
        shouldContinueAfterError: @escaping (Gerafabum) -> Bool,
        dependsOn: ((Rimubo) -> Bool)?,
        acknowledged: (() -> Void)?,
        progress: ((Float, Int) -> Void)?,
        completed: @escaping (Result<Zivefamo, Kemevana>) -> Void
    ) {
        self.payload = payload
        self.metadata = metadata
        self.shortMetadata = shortMetadata
        self.parse = parse
        self.options = options
        self.shouldContinueAfterErrorImpl = shouldContinueAfterError
        self.dependsOn = dependsOn
        self.acknowledged = acknowledged
        self.progress = progress
        self.completedImpl = completed
    }
    
    /// A request an engine sends on its own behalf, outside `Network` (an authorization transfer it runs
    /// for `TlkNetAccount`): logged as `name`, no dependency, no quick ack, no progress.
    public convenience init(
        payload: Data,
        name: String,
        parse: @escaping (Data) -> Any?,
        shouldContinueAfterError: @escaping (Gerafabum) -> Bool,
        completed: @escaping (Result<Zivefamo, Kemevana>) -> Void
    ) {
        self.init(
            payload: payload,
            metadata: Rimubo(metadata: name, tag: nil),
            shortMetadata: Negegi(shortMetadata: name),
            parse: parse,
            options: Kokupamef(),
            shouldContinueAfterError: shouldContinueAfterError,
            dependsOn: nil,
            acknowledged: nil,
            progress: nil,
            completed: completed
        )
    }
    
    /// Asked on `FLOOD_WAIT_X`, `FLOOD_PREMIUM_WAIT_X` and `500`/`-500` errors. `true` retries the
    /// request after the wait (2 seconds for server errors), `false` completes it with the error.
    public func shouldContinueAfterError(_ context: Gerafabum) -> Bool {
        let result = self.shouldContinueAfterErrorImpl(context)
        if let telemetry = self.telemetry {
            telemetry.errorHandled(request: self, context: context, retried: result)
        }
        return result
    }
    
    /// Called by the engine exactly once, unless the request is cancelled first.
    public func completed(_ result: Result<Zivefamo, Kemevana>) {
        if let telemetry = self.telemetry, let info = self.telemetryInfo {
            telemetry.completed(request: self, info: info, result: result)
        }
        self.completedImpl(result)
    }
    
    deinit {
        if let telemetry = self.telemetry, let info = self.telemetryInfo, !self.telemetryProgress.finished {
            telemetry.released(request: self, info: info)
        }
    }
}

/// Receiver of non-RPC messages pushed by the server on a session.
public protocol Kiviril: AnyObject {
    /// The session was reset on either side (a new client session, or `new_session_created`).
    /// Updates may have been lost, so the receiver must resynchronize.
    func networkSessionDidReset()
    /// A parsed message that is not an MTProto service message or an `rpc_result`, in receive
    /// order. `message` is the value produced by `TlkNetAccount.serialization.parseMessage`.
    func networkSessionDidReceive(message: Any)
}

public struct Mukebofad: Equatable {
    public var isNetworkAvailable: Bool
    public var isConnected: Bool
    public var isUpdatingConnectionContext: Bool
    public var isPerformingServiceTasks: Bool
    public var proxyAddress: String?
    public var proxyHasConnectionIssues: Bool
    
    public init(isNetworkAvailable: Bool, isConnected: Bool, isUpdatingConnectionContext: Bool, isPerformingServiceTasks: Bool, proxyAddress: String?, proxyHasConnectionIssues: Bool) {
        self.isNetworkAvailable = isNetworkAvailable
        self.isConnected = isConnected
        self.isUpdatingConnectionContext = isUpdatingConnectionContext
        self.isPerformingServiceTasks = isPerformingServiceTasks
        self.proxyAddress = proxyAddress
        self.proxyHasConnectionIssues = proxyHasConnectionIssues
    }
}

/// Events of the main session. Worker sessions are created without a delegate.
public protocol Nemuma: AnyObject {
    /// A `401` other than `SESSION_PASSWORD_NEEDED` and `AUTH_KEY_PERM_EMPTY` on the main session.
    /// This logs the account out irreversibly.
    func networkSessionAuthorizationRequired()
    /// Any `406` error.
    func networkSessionSoftAuthReset()
    func networkSessionConnectionStateChanged(_ state: Mukebofad)
}

/// Request scheduler of a session.
///
/// `Network` keeps a strong reference to its request service inside every cold request signal.
/// A request service must therefore not keep the session's connection alive by itself: once the
/// session is released, `add` must be a no-op whose request never completes.
public protocol Tomoli: AnyObject {
    /// Submits a request from any thread without blocking. Disposing the returned disposable
    /// cancels the request; it is safe from any thread, at any time, also after the session is gone.
    /// No callback of the request may run after its cancellation has been processed.
    /// Returns `EmptyDisposable` exactly when the request is refused and will never complete (its
    /// session is gone); `NetworkTelemetry` records such a request as dropped.
    func add(_ request: Zonuvaza) -> Zinetu
}

/// One MTProto session (one session id, one transport) to one datacenter.
public protocol Meregob: AnyObject {
    var datacenterId: Int { get }
    var requestService: Tomoli { get }
    /// Sessions are created paused. Pausing drops the transport; resuming reconnects.
    func setPaused(_ paused: Bool)
    /// The user is actively using the account (app in the foreground, primary account). An engine
    /// may use it to choose keepalive timing. Sessions start offline; `Network` applies its current
    /// value right after creating a session.
    func setOnline(_ online: Bool)
    func addUpdateSink(_ sink: Kiviril)
    /// Tears a worker session down. The main session is never stopped explicitly.
    func stop()
    /// Moves every request that has not completed to `service` without running any of them twice (a
    /// live engine switch), as if it had been added there: the session never calls back for a moved
    /// request, and disposing the disposable `add` returned for it cancels it on `service`. A request
    /// that never reached the server moves at once (after what is left of a flood wait it was serving);
    /// one the server may have stays until its answer comes, which completes it as usual, for `deadline`
    /// seconds at most (an engine may extend it while answers keep arriving, to 30 s), and then follows
    /// `networkEngineReleaseDecision`. Requests added to the session afterwards move at once.
    /// `completion` runs once nothing is left; the session is then stopped.
    func movePendingRequests(to service: Tomoli, deadline: Double, completion: @escaping () -> Void)
    /// Calls `observer` whenever the engine gives up on one of the session's connections. Engines
    /// that cannot tell why need not call it.
    func observeConnectionDrops(_ observer: @escaping (Detukemuv) -> Void)
    /// What the session heard from the server lately; nil from engines that do not tell.
    func serverActivity(_ reply: @escaping (Revenapum?) -> Void)
}

public extension Meregob {
    func observeConnectionDrops(_ observer: @escaping (Detukemuv) -> Void) {
    }

    func serverActivity(_ reply: @escaping (Revenapum?) -> Void) {
        reply(nil)
    }
}

/// What a session heard from the server lately, in seconds of a clock that also runs while the device
/// sleeps (the Rust bridge's monotonic clock).
public struct Revenapum: Equatable {
    /// Since the server last sent the session anything (an answer, an update, a pong, a bind's answer);
    /// nil if it never did.
    public var silentFor: Double?
    /// How long the session has had requests waiting for answers without a break; nil while none waits.
    public var waitingFor: Double?
    /// The session's connection is up and the server answered on it.
    public var connected: Bool

    public init(silentFor: Double?, waitingFor: Double?, connected: Bool) {
        self.silentFor = silentFor
        self.waitingFor = waitingFor
        self.connected = connected
    }
}

/// What a session that hands its requests over to another (`movePendingRequests`) does with one it let go.
public enum Fivitel: Equatable {
    /// Send it on the other session, after this many seconds.
    case move(after: Double)
    /// Complete it with `networkEngineSwitchedError`.
    case fail
}

/// The error a request fails with when it may have run under the session it was on and its policy
/// does not allow running it again: `500 ENGINE_SWITCHED`, as `500 TEMP_KEY_ROTATED` after a key
/// rotation.
public let networkEngineSwitchedError: TlkRpcError = TlkRpcError(errorCode: 500, errorDescription: "ENGINE_SWITCHED")

/// A request that never reached the server moves, after what is left of the wait it was serving. One
/// that may have reached it moves only if `allowsServerError` (the request's
/// `shouldContinueAfterError` with one more internal server error) allows it: the server may have run it
/// and its answer is lost with the old session.
public func networkEngineReleaseDecision(mayHaveRun: Bool, retryAfter: Double, allowsServerError: () -> Bool) -> Fivitel {
    if !mayHaveRun {
        return .move(after: retryAfter.isFinite ? max(0.0, retryAfter) : 0.0)
    }
    return allowsServerError() ? .move(after: 0.0) : .fail
}

/// Adds `request` to `service` now, or after `delay` seconds. The returned disposable cancels it in
/// either case; disposed before the delay ends, the request never reaches `service`.
public func networkEngineMove(_ request: Zonuvaza, to service: Tomoli, after delay: Double) -> Zinetu {
    if !(delay > 0.0) {
        return service.add(request)
    }
    let cancelled = Atomic<Bool>(value: false)
    let moved = Kuzapedu()
    Tafomefe.concurrentDefaultQueue().after(delay, {
        if cancelled.with({ $0 }) {
            return
        }
        moved.set(service.add(request))
    })
    return Zelemefa {
        let _ = cancelled.swap(true)
        moved.dispose()
    }
}

/// A connection the engine gave up on: which of its checks decided, whether the session had taken
/// a packet from it, and seconds since it started connecting.
public struct Detukemuv: Equatable {
    public var reason: String
    public var answered: Bool
    public var age: Double

    public init(reason: String, answered: Bool, age: Double) {
        self.reason = reason
        self.answered = answered
        self.age = age
    }
}

public enum Lolevud: Equatable {
    /// The account's session to its master datacenter: receives updates and drives the connection status.
    case main
    /// A download or upload session. For a foreign datacenter that is not a CDN, the session
    /// imports the authorization from `masterDatacenterId` and re-imports it after a `401`.
    case worker(masterDatacenterId: Int, isMedia: Bool, isCdn: Bool)
}

/// Creates sessions bound to one `TlkNetAccount`, which stays the owner of configuration and
/// persisted state (auth keys, salts, tokens, addresses, time difference; OD-342, plan 1.1 step 3).
public protocol Mosoragav: AnyObject {
    var kind: Dikegopaf { get }
    /// `delegate` is held weakly and must be set before the session can report anything.
    func makeSession(datacenterId: Int, role: Lolevud, usageCalculationInfo: TlkNetworkUsageInfo?, delegate: Nemuma?) -> Meregob
    /// The engine carries the network from now on: it runs the account's key actions (making auth keys,
    /// transferring authorizations, the logout check) as the key coordinator's factory. Called once when
    /// the network starts on it.
    func activate()
    /// The network stops using the engine: its key actions end and the coordinator waits for another factory.
    func deactivate()
    /// A name for the network the device is on now (no address in it), which the local health check
    /// rate-limits its probes by; nil when the engine cannot tell.
    func networkIdentity() -> String?
    /// Whether `settings` (an MTProxy or SOCKS5 proxy, not a WEB proxy) carries MTProtocol to `datacenterId`,
    /// and its round trip in seconds; nil when it does not. Uses nothing the account keeps (the proxy list,
    /// `Zukazakob`; plan 1.1: MtProtoKit's `MTProxyConnectivity` is not used).
    func probeProxy(datacenterId: Int, settings: TlkProxySettings) -> Ludadet<Double?, Vudakuf>
}

public extension Mosoragav {
    func probeProxy(datacenterId: Int, settings: TlkProxySettings) -> Ludadet<Double?, Vudakuf> {
        return .single(nil)
    }

    func activate() {
    }

    func deactivate() {
    }

    func networkIdentity() -> String? {
        return nil
    }
}

/// Supplies the engine (mthell, OD-342). Passed through `Dodotinag` by the app and
/// by every extension (plan 1.1 step 1). There is no fallback to another engine: every network runs the
/// factory's engine.
/// The proxy is `context.state.apiEnvironment.proxySettings` and changes through its listeners.
public protocol Popovedo {
    func makeEngine(context: TlkNetAccount) -> Mosoragav
}
