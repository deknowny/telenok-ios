import Foundation
import TlkReactive
import TlkNetworkUsage
import TlkKernel
import TlkNetContext
import MTHellEngineFFI
import Godaduta
import TlkWireCrypto

struct Somibu {
    var isCancelled = false
    var moved: Zinetu?
}

final class Kinetilu {
    let request: Zonuvaza
    let localId: UInt64
    let flags: UInt32
    let expectedResponseSize: UInt32
    let control = Atomic<Somibu>(value: Somibu())
    var engineId: UInt64 = 0
    var isInEngine = false
    var isFinished = false
    var errorState = Genide()
    var resubmitTimer: TlkReactive.Timer?
    var verificationCancel: (() -> Void)?
    var verificationTimer: TlkReactive.Timer?

    init(request: Zonuvaza, localId: UInt64, flags: UInt32, expectedResponseSize: UInt32) {
        self.request = request
        self.localId = localId
        self.flags = flags
        self.expectedResponseSize = expectedResponseSize
    }

    var isCancelled: Bool {
        return self.control.with { $0.isCancelled }
    }

    func releaseResources() {
        self.resubmitTimer?.invalidate()
        self.resubmitTimer = nil
        self.verificationCancel?()
        self.verificationCancel = nil
        self.verificationTimer?.invalidate()
        self.verificationTimer = nil
    }
}

final class Gotuvan: Tomoli {
    weak var session: Lunezap?

    init() {
    }

    func add(_ request: Zonuvaza) -> Zinetu {
        guard let session = self.session else {
            return EmptyDisposable
        }
        return session.add(request)
    }
}

final class Lunezap: Meregob, Lanakig {
    let datacenterId: Int
    let requestService: Tomoli
    let queue: Tafomefe

    private let runtime: Pivonepep
    private let engine: OpaquePointer?
    private let context: TlkNetAccount
    private let isMain: Bool
    private let isCdn: Bool
    private let isMedia: Bool
    private let masterDatacenterId: Int
    private let requiresForeignAuthToken: Bool
    private let requiredAuthToken: Int64?
    private let withoutUpdates: Bool
    private let mailbox: Vuvubusar
    private let listener: Tabupopus
    private weak var delegate: Nemuma?
    private let usageManager: TlkNetworkUsageManager?
    private var selector: TlkAuthKeySelector
    private var obfuscationDatacenterId: Int16
    private let isStopped = Atomic<Bool>(value: false)
    private var handle: MTSessionHandle = 0
    private var logPrefix: String

    private var pendingById: [UInt64: Kinetilu] = [:]
    private var activeRequests: [Kinetilu] = []
    private var activeByLocalId: [UInt64: Kinetilu] = [:]
    private var heldRequests: [Kinetilu] = []
    private var verifyingRequests: [UInt64: Kinetilu] = [:]
    private var sinks: [Kiviril] = []
    private var dropObservers: [(Detukemuv) -> Void] = []

    private var externallyPaused = true
    private var appliedPaused = true
    private var appliedOnline = false
    private var holdForReplacementKey = false
    private var holdForUnsupportedProxy = false

    /// Set by `movePendingRequests`: the session is leaving, and its requests go there.
    private var drainTarget: Tomoli?
    private var drainCompletions: [() -> Void] = []
    private var drainBackstop: TlkReactive.Timer?

    private let registry: Moripi
    private let importsAuthorization: Bool
    private let exportable = Atomic<Bool>(value: false)
    private var lastCompletedKeyId: Int64?
    private var lastCompletedAt: Double = 0.0
    /// When the server last sent anything but a completion (`rustEngineMonotonicNow`), and since when
    /// requests have waited without a break: the local health check's view (`serverActivity`).
    private var lastHeardAt: Double = -Double.infinity
    private var busySince: Double?

    private var installedKeyId: Int64?
    private var installedKeyAt: Double = -Double.infinity
    private var awaitingKey = false
    private var rejectedKeyId: Int64?
    private var authTokenReady: Bool

    private let runsPfs: Bool
    private let httpPort: UInt16
    private var temporaryKeyId: Int64?
    private var madeTemporaryKey: (keyId: Int64, key: Data, salt: Int64)?

    private var schemes: [TlkTransportScheme]
    private var addressFingerprint: [String]
    private var requestedSchemes = false
    private var apiEnvironment: TlkApiEnvironment

    private var lastEventKind: Tutitifav?
    private var lastConnectionFlags: Tatefa?
    private var lastEngineProxyAddress: String?
    private var lastNetworkIsCellular = false
    private var lastReportedState: Mukebofad?
    private var connectionWatchdog: TlkReactive.Timer?
    private var connectionWatchdogDelay: Double = Lunezap.connectionWatchdogInitialDelay
    private var connectionProblemsReported = false

    private static let connectionWatchdogInitialDelay: Double = 20.0
    private static let connectionWatchdogMaxDelay: Double = 320.0
    private static let permanentKeyImmunity: Double = 60.0
    private static let temporaryKeyMinimumLifetime: Int32 = 300

    /// `importsAuthorization`: a worker that imports the account's authorization to `datacenterId` itself
    /// (`Zofonuvon`), so it waits for no token.
    init(runtime: Pivonepep, context: TlkNetAccount, datacenterId: Int, role: Lolevud, usageCalculationInfo: TlkNetworkUsageInfo?, delegate: Nemuma?, serverPublicKeys: [String], httpPort: UInt16, importsAuthorization: Bool = false) {
        self.runtime = runtime
        self.httpPort = httpPort
        self.engine = runtime.engine
        self.context = context
        self.datacenterId = datacenterId
        self.delegate = delegate
        self.registry = Moripi.of(context)
        self.importsAuthorization = importsAuthorization

        let roleName: String
        switch role {
        case .main:
            self.isMain = true
            self.isCdn = false
            self.isMedia = false
            self.masterDatacenterId = datacenterId
            roleName = "main"
        case let .worker(masterDatacenterId, isMedia, isCdn):
            self.isMain = false
            self.isCdn = isCdn && !importsAuthorization
            self.isMedia = isMedia && !importsAuthorization
            self.masterDatacenterId = masterDatacenterId
            roleName = importsAuthorization ? "transfer" : (isCdn ? "cdn" : (isMedia ? "media" : "worker"))
        }
        self.requiresForeignAuthToken = rustEngineRequiresForeignAuthToken(isMain: self.isMain, isCdn: self.isCdn, datacenterId: datacenterId, masterDatacenterId: self.masterDatacenterId, importsAuthorization: importsAuthorization)
        self.runsPfs = rustEngineRunsPfs(isCdn: self.isCdn, useTempAuthKeys: context.state.useTempAuthKeys, publicKeyCount: serverPublicKeys.count)
        self.requiredAuthToken = self.requiresForeignAuthToken ? Int64(datacenterId) : nil

        self.queue = Tafomefe(name: "me.telenok.MTProtoRust.session")
        self.mailbox = Vuvubusar(queue: self.queue)
        self.listener = Tabupopus(queue: self.queue)
        self.usageManager = usageCalculationInfo.map { TlkNetworkUsageManager(info: $0) }
        let requestService = Gotuvan()
        self.requestService = requestService
        self.apiEnvironment = context.state.apiEnvironment
        self.withoutUpdates = !self.isMain || self.apiEnvironment.disableUpdates

        if let requiredAuthToken = self.requiredAuthToken {
            self.authTokenReady = context.state.authToken(datacenterId: datacenterId) == requiredAuthToken
        } else {
            self.authTokenReady = true
        }

        let schemes = Lunezap.loadSchemes(context: context, datacenterId: datacenterId, isMedia: self.isMedia, apiEnvironment: self.apiEnvironment)
        self.schemes = schemes
        self.addressFingerprint = Lunezap.fingerprint(schemes)
        let preferForMedia = schemes.first?.address.preferForMedia ?? false
        self.selector = Lunezap.authInfoSelector(context: context, isCdn: self.isCdn, preferForMedia: preferForMedia)
        self.obfuscationDatacenterId = rustEngineObfuscationDatacenterId(datacenterId: datacenterId, isTestingEnvironment: context.isTestingEnvironment, preferForMedia: preferForMedia, reviewServer: context.state.serverPublicKeysOverride != nil)
        self.holdForUnsupportedProxy = (self.apiEnvironment.proxySettings?.webProxy ?? false) && !runtime.carriesWebProxy
        self.logPrefix = "\(tlkLit("wvr3u6nvstye3e7eznwvmxprfrta"))\(datacenterId) \(roleName)]"

        let authInfo = context.state.authInfo(datacenterId: datacenterId, selector: self.keySelector)

        let arena = Lozilabel()
        var setup = MTSessionSetup()
        setup.datacenter_id = Int32(datacenterId)
        setup.obfuscation_dc_id = self.obfuscationDatacenterId
        setup.role = rustEngineSessionRole(isMain: self.isMain, isCdn: self.isCdn, datacenterId: datacenterId, masterDatacenterId: self.masterDatacenterId, importsAuthorization: importsAuthorization).rawValue
        setup.framing = UInt8(MTFramingAbridged)
        let addresses = Lunezap.makeAddresses(schemes, arena: arena)
        setup.addresses = arena.array(addresses)
        setup.address_count = addresses.count
        setup.proxy = Lunezap.makeProxy(self.apiEnvironment.proxySettings, arena: arena)
        if let authInfo = authInfo, let material = Lunezap.makeKeyMaterial(authInfo, includeInitHash: !self.runsPfs, arena: arena) {
            setup.auth_key = material.key
            setup.salts = material.salts
            setup.salt_count = material.saltCount
            setup.has_init_hash = material.hasInitHash
            setup.init_hash = material.initHash
            self.installedKeyId = authInfo.authKeyId
        }
        setup.generate_key = 0
        setup.environment = arena.value(Lunezap.makeEnvironment(self.apiEnvironment, layer: Lunezap.currentLayer(context), arena: arena))
        setup.time_difference = context.state.globalTimeDifference()
        setup.online = 0
        setup.paused = 1
        setup.keep_connected = self.isMain ? 1 : 0
        setup.idle_disconnect_after = self.isMain ? 0.0 : 60.0
        setup.request_timeout = 5.0
        if self.runsPfs {
            let publicKeys = serverPublicKeys.map { arena.string($0) }
            setup.public_keys_pem = arena.array(publicKeys)
            setup.public_key_count = publicKeys.count
            setup.pfs_lifetime = context.state.tempKeyExpiration
            setup.pfs_make_permanent_key = 0
            if let stored = self.storedTemporaryKey(), let temporaryKey = Lunezap.makeTemporaryKey(stored, timeDifference: context.state.globalTimeDifference(), arena: arena) {
                setup.pfs_temporary_key = arena.value(temporaryKey)
            }
        }

        let mailbox = self.mailbox
        let handle: MTSessionHandle = withExtendedLifetime(arena) {
            return withUnsafePointer(to: &setup) { pointer in
                return runtime.createSession(setup: pointer, mailbox: mailbox)
            }
        }
        self.handle = handle
        self.logPrefix = "[MTProtoRust#\(handle) dc\(datacenterId) \(roleName)]"

        self.mailbox.attach(self)
        self.listener.session = self
        requestService.session = self

        context.state.addListener(self.listener)
        context.auth.addListener(self.listener)
        if !self.isCdn {
            self.registry.register(self)
        }

        if handle == 0 {
            rustEngineImportantLog("\(self.logPrefix)\(tlkLit("nv2yrjghrin3yo5kd42ze6f5qmnt7var4rjzhtaun7g6ixvemj7ch64xlhjwatcift67rmkn5d5spb3gs3e6re5c46nzgwxj2ezl7qn3rm2zgmvzje"))")
        } else {
            rustEngineLog("\(self.logPrefix) created, key \(authInfo != nil ? "present" : "missing") selector \(self.selector.rawValue)\(self.runsPfs ? ", PFS in the engine" : ""), \(addresses.count) addresses, token \(self.requiresForeignAuthToken ? (self.authTokenReady ? "ready" : "missing") : "not required")")
            if self.isMain {
                rustRouteLog("\(self.logPrefix) \(addresses.count) addresses, key \(authInfo != nil ? "present" : "missing"), transport tcp\(RustRouteDebug.simulatesBlock ? ", direct blocked (simulated)" : "")")
            }
            if let engine = self.engine, !self.isCdn {
                mt_session_set_transport(engine, handle, rustEngineSessionTransport, self.httpPort)
                // The review server (own keys) has no web endpoint: Telegram's would only fail.
                if #available(macOS 10.14, iOS 12.0, *), context.state.serverPublicKeysOverride == nil {
                    Lunezap.setWebEndpoint(engine: engine, handle: handle, isTestingEnvironment: context.isTestingEnvironment)
                }
            }
        }

        if self.requiresForeignAuthToken && !self.authTokenReady, let engine = self.engine, handle != 0 {
            mt_session_set_auth_token_ready(engine, handle, 0)
        }
    }

    deinit {
        if !self.isStopped.swap(true) {
            self.teardown()
        }
        self.releaseQueueResources()
    }

    func stop() {
        if self.isStopped.swap(true) {
            return
        }
        rustEngineLog("\(self.logPrefix) stop")
        self.teardown()
        self.queue.async { [weak self] in
            self?.releaseQueueResources()
        }
    }

    private func teardown() {
        let _ = self.exportable.swap(false)
        self.registry.unregister(self)
        self.runtime.destroySession(handle: self.handle)
        self.context.state.removeListener(self.listener)
        self.context.auth.removeListener(self.listener)
    }

    /// A running main session: the account's authorization can be exported through it.
    var servesExports: Bool {
        return self.exportable.with { $0 }
    }

    /// The permanent key the session's last answered call ran under, and when (`rustEngineMonotonicNow`),
    /// replied on the session's queue.
    func lastCompletion(_ reply: @escaping ((keyId: Int64, at: Double)?) -> Void) {
        self.queue.async { [weak self] in
            guard let self = self, let keyId = self.lastCompletedKeyId else {
                reply(nil)
                return
            }
            reply((keyId, self.lastCompletedAt))
        }
    }

    /// The permanent key the session talks for (under PFS) or under. Only on `queue`, where requests
    /// complete.
    var installedPermanentKeyId: Int64? {
        return self.installedKeyId
    }

    private func releaseQueueResources() {
        if let keyId = self.lastCompletedKeyId {
            self.registry.noteAnswered(datacenterId: self.datacenterId, keyId: keyId, at: self.lastCompletedAt)
        }
        for request in self.activeRequests {
            request.releaseResources()
        }
        for (_, request) in self.verifyingRequests {
            request.releaseResources()
        }
        self.connectionWatchdog?.invalidate()
        self.connectionWatchdog = nil
        self.drainBackstop?.invalidate()
        self.drainBackstop = nil
        self.drainTarget = nil
    }

    func setPaused(_ paused: Bool) {
        self.queue.async { [weak self] in
            guard let self = self, !self.isStopped.with({ $0 }) else {
                return
            }
            if self.externallyPaused == paused {
                return
            }
            self.externallyPaused = paused
            if self.isMain {
                let _ = self.exportable.swap(!paused && !self.isDraining)
            }
            rustEngineImportantLog("\(self.logPrefix) \(paused ? "pause" : "resume")")
            if !paused {
                self.refreshSchemes()
                self.resetConnectionWatchdogBackoff()
            }
            self.applyPaused()
            if !paused && !self.isDraining {
                if self.awaitingKey {
                    self.requestAwaitedKey()
                }
                self.ensureAuthToken()
            }
            self.updateConnectionWatchdog()
            self.reportConnectionState()
        }
    }

    func setOnline(_ online: Bool) {
        self.queue.async { [weak self] in
            guard let self = self, !self.isStopped.with({ $0 }) else {
                return
            }
            if self.appliedOnline == online {
                return
            }
            self.appliedOnline = online
            rustEngineLog("\(self.logPrefix) \(online ? "online" : "offline")")
            guard let engine = self.engine, self.handle != 0 else {
                return
            }
            mt_session_set_online(engine, self.handle, online ? 1 : 0)
        }
    }

    func addUpdateSink(_ sink: Kiviril) {
        self.queue.async { [weak self] in
            self?.sinks.append(sink)
        }
    }

    func observeConnectionDrops(_ observer: @escaping (Detukemuv) -> Void) {
        self.queue.async { [weak self] in
            self?.dropObservers.append(observer)
        }
    }

    func serverActivity(_ reply: @escaping (Revenapum?) -> Void) {
        self.queue.async { [weak self] in
            guard let self = self, !self.isStopped.with({ $0 }), !self.isDraining else {
                reply(nil)
                return
            }
            let now = rustEngineMonotonicNow()
            let heard = max(self.lastHeardAt, self.lastCompletedAt > 0.0 ? self.lastCompletedAt : -Double.infinity)
            let flags = self.lastConnectionFlags
            let connected = flags.map(rustEngineHasAnsweredConnection) ?? false
            reply(Revenapum(silentFor: heard.isFinite ? max(0.0, now - heard) : nil, waitingFor: self.busySince.map { max(0.0, now - $0) }, connected: connected))
        }
    }

    func add(_ request: Zonuvaza) -> Zinetu {
        let flags = rustEngineRequestFlags(wantsQuickAck: request.acknowledged != nil, wantsProgress: request.progress != nil, needsTimeoutTimer: request.options.needsTimeoutTimer, withoutUpdates: self.withoutUpdates)
        let localId = self.runtime.nextRequestId()
        let pending = Kinetilu(request: request, localId: localId, flags: flags, expectedResponseSize: rustEngineExpectedResponseSize(request.options.expectedResponseSize))
        self.queue.async { [weak self] in
            self?.submit(pending)
        }
        let control = pending.control
        let queue = self.queue
        return Zelemefa { [weak self] in
            var moved: Zinetu?
            let _ = control.modify { current in
                var updated = current
                updated.isCancelled = true
                moved = current.moved
                return updated
            }
            if let moved = moved {
                moved.dispose()
            } else {
                queue.async {
                    self?.cancel(localId: localId)
                }
            }
        }
    }

    /// The engine drains the session (`mt_session_drain`): a request that never reached the server comes
    /// back at once and moves to `service`; one the server may have stays until its answer, which completes
    /// it here, or until the deadline, after which it moves only if its policy allows a server error
    /// (`networkEngineReleaseDecision`), as after a key rotation. `completion` runs when the engine closes
    /// the session, with nothing left.
    func movePendingRequests(to service: Tomoli, deadline: Double, completion: @escaping () -> Void) {
        let _ = self.exportable.swap(false)
        self.queue.async { [weak self] in
            guard let self = self, !self.isStopped.with({ $0 }) else {
                completion()
                return
            }
            let _ = self.exportable.swap(false)
            self.drainCompletions.append(completion)
            if self.drainTarget != nil {
                return
            }
            self.drainTarget = service
            self.connectionWatchdog?.invalidate()
            self.connectionWatchdog = nil
            rustEngineImportantLog("\(self.logPrefix)\(tlkLit("d3q5cx6zhk22lz5ixlwjfc27erngkzsb56zescmqaqum7eq2xcma"))\(self.activeRequests.count)\(tlkLit("p7e3u6gcw7krjxgwq3bnq3txqtlgsmyz"))\(deadline) s")
            for pending in self.activeRequests where !pending.isInEngine && !pending.isFinished && !pending.isCancelled {
                self.moveToDrainTarget(pending, after: 0.0)
            }
            guard let engine = self.engine, self.handle != 0 else {
                self.finishDrain()
                return
            }
            mt_session_drain(engine, self.handle, deadline)
            let backstop = TlkReactive.Timer(timeout: Lunezap.drainLongest + Lunezap.drainBackstopMargin, repeat: false, completion: { [weak self] in
                guard let self = self else {
                    return
                }
                rustEngineImportantLog("\(self.logPrefix)\(tlkLit("rjbzfgio2r2ogzbpezwlcne45s76ykhhsi3ag2d7yzgcls4oaqdc6lkqdnd7themuekgwpkenkxw2j2n2nfwqf2p5l73anesoqugw"))")
                self.finishDrain()
            }, queue: self.queue)
            self.drainBackstop = backstop
            backstop.start()
        }
    }

    /// The engine's longest drain (`DRAIN_MAX`): it extends the deadline while answers keep coming.
    private static let drainLongest: Double = 30.0
    private static let drainBackstopMargin: Double = 15.0

    /// The session hands its requests over (`movePendingRequests`): it no longer speaks for the account.
    private var isDraining: Bool {
        return self.drainTarget != nil
    }

    private func moveToDrainTarget(_ pending: Kinetilu, after delay: Double) {
        guard let target = self.drainTarget else {
            return
        }
        let engineId = pending.engineId
        self.finish(pending)
        let disposable = networkEngineMove(pending.request, to: target, after: delay)
        var isCancelled = false
        let _ = pending.control.modify { current in
            var updated = current
            updated.moved = disposable
            isCancelled = current.isCancelled
            return updated
        }
        if isCancelled {
            disposable.dispose()
        }
        rustEngineLog("\(self.logPrefix) moved #\(engineId) \(pending.request.shortMetadata.description)\(delay > 0.0 ? " after \(delay) s" : "")")
    }

    private func handleReleased(_ event: Bidalo) {
        guard let pending = self.pendingById[event.requestId] else {
            return
        }
        self.pendingById.removeValue(forKey: event.requestId)
        pending.isInEngine = false
        if pending.isCancelled || pending.isFinished {
            self.finish(pending)
            return
        }
        if self.drainTarget == nil {
            rustEngineImportantLog("\(self.logPrefix) #\(event.requestId)\(tlkLit("n6y3tigsgkbsvfqkndgbhdgdmt75xxvvj5tqhjxnpj53u4e6ual5u2hohfrrctclpi"))")
            self.finish(pending)
            pending.request.completed(.failure(Kemevana(error: networkEngineSwitchedError, info: Rezudut(timestamp: 0.0, networkType: self.lastNetworkIsCellular ? 1 : 0, duration: 0.0))))
            return
        }
        let mayHaveRun = rustEngineReleasedMayHaveRun(flags: event.flags)
        let decision = networkEngineReleaseDecision(mayHaveRun: mayHaveRun, retryAfter: event.value1, allowsServerError: {
            let errorContext = pending.errorState.applyServerError()
            return pending.request.shouldContinueAfterError(Gerafabum(floodWaitSeconds: errorContext.floodWaitSeconds, floodWaitErrorText: errorContext.floodWaitErrorText, internalServerErrorCount: errorContext.internalServerErrorCount))
        })
        if pending.isCancelled || pending.isFinished {
            self.finish(pending)
            return
        }
        switch decision {
        case let .move(delay):
            self.moveToDrainTarget(pending, after: delay)
        case .fail:
            rustEngineImportantLog("\(self.logPrefix) #\(event.requestId) \(pending.request.shortMetadata.description) may have run here and may not run again: \(networkEngineSwitchedError.errorDescription ?? "")")
            self.finish(pending)
            pending.request.completed(.failure(Kemevana(error: networkEngineSwitchedError, info: Rezudut(timestamp: 0.0, networkType: self.lastNetworkIsCellular ? 1 : 0, duration: 0.0))))
        }
    }

    /// The engine closed the drained session (or never would): whatever is left follows the same rule,
    /// as possibly run if the engine had it, and the switch completes.
    private func finishDrain() {
        if self.drainCompletions.isEmpty {
            return
        }
        self.drainBackstop?.invalidate()
        self.drainBackstop = nil
        let left = self.activeRequests.filter { !$0.isFinished && !$0.isCancelled }
        for pending in left {
            if pending.isInEngine, pending.engineId != 0 {
                if let engine = self.engine, self.handle != 0 {
                    mt_session_cancel(engine, self.handle, pending.engineId)
                }
                var event = MTEvent()
                event.kind = MTEventKindReleased
                event.request_id = pending.engineId
                event.flags = rustEngineReleasedMayHaveRunFlag
                self.handleReleased(withUnsafePointer(to: &event) { Bidalo($0) })
            } else {
                self.moveToDrainTarget(pending, after: 0.0)
            }
        }
        if !left.isEmpty {
            rustEngineImportantLog("\(self.logPrefix) \(left.count)\(tlkLit("2o3xw6dstz6de7krvyza3ac6ztzxh4td5asrmbk2v26suexboysgbsboxxfqq6bo"))")
        }
        let completions = self.drainCompletions
        self.drainCompletions.removeAll()
        rustEngineImportantLog("\(self.logPrefix) drained")
        for completion in completions {
            completion()
        }
    }

    private func cancel(localId: UInt64) {
        guard let pending = self.activeByLocalId[localId] else {
            return
        }
        self.cancel(pending)
    }

    private func submit(_ pending: Kinetilu) {
        if pending.isCancelled || self.isStopped.with({ $0 }) {
            return
        }
        if self.activeRequests.isEmpty {
            self.busySince = rustEngineMonotonicNow()
        }
        self.activeRequests.append(pending)
        self.activeByLocalId[pending.localId] = pending
        if self.isDraining {
            self.moveToDrainTarget(pending, after: 0.0)
            return
        }
        self.sendToEngine(pending)
        self.updateConnectionWatchdog()
    }

    private func sendToEngine(_ pending: Kinetilu) {
        if self.isDraining {
            self.moveToDrainTarget(pending, after: 0.0)
            return
        }
        guard let engine = self.engine, self.handle != 0 else {
            return
        }
        if self.requiresForeignAuthToken && self.installedKeyId == nil {
            if !self.heldRequests.contains(where: { $0 === pending }) {
                self.heldRequests.append(pending)
            }
            return
        }
        var invokeAfter: UInt64 = 0
        if let dependsOn = pending.request.dependsOn {
            let earlier = self.activeRequests.firstIndex(where: { $0 === pending }).map { self.activeRequests[..<$0] } ?? self.activeRequests[...]
            let candidates = earlier.filter { $0.isInEngine }
            if let index = rustEngineDependencyIndex(candidates: candidates, accepts: { dependsOn($0.request.metadata) }) {
                invokeAfter = candidates[index].engineId
            }
        }
        let requestId = self.runtime.nextRequestId()
        if requestId == 0 {
            return
        }
        if pending.engineId != 0 {
            self.pendingById.removeValue(forKey: pending.engineId)
        }
        pending.engineId = requestId
        pending.isInEngine = true
        self.pendingById[requestId] = pending
        let payload = pending.request.payload
        payload.withUnsafeBytes { bytes in
            var request = RustEngineFFIRequest()
            request.id = requestId
            request.body = MTBytes(data: bytes.baseAddress?.assumingMemoryBound(to: UInt8.self), length: bytes.count)
            request.flags = pending.flags
            request.expected_response_size = pending.expectedResponseSize
            request.invoke_after = invokeAfter
            mt_session_send(engine, self.handle, &request)
        }
        rustEngineLog("\(self.logPrefix) send #\(requestId) \(pending.request.shortMetadata.description)\(invokeAfter != 0 ? " after #\(invokeAfter)" : "")")
    }

    private func cancel(_ pending: Kinetilu) {
        if pending.isFinished {
            return
        }
        let engineId = pending.engineId
        let wasInEngine = pending.isInEngine
        self.finish(pending)
        if wasInEngine, engineId != 0, let engine = self.engine, self.handle != 0 {
            mt_session_cancel(engine, self.handle, engineId)
            rustEngineLog("\(self.logPrefix) cancel #\(engineId)")
        }
    }

    private func finish(_ pending: Kinetilu) {
        pending.isFinished = true
        pending.isInEngine = false
        pending.releaseResources()
        if pending.engineId != 0, self.pendingById[pending.engineId] === pending {
            self.pendingById.removeValue(forKey: pending.engineId)
        }
        if pending.engineId != 0, self.verifyingRequests[pending.engineId] === pending {
            self.verifyingRequests.removeValue(forKey: pending.engineId)
        }
        if self.activeByLocalId.removeValue(forKey: pending.localId) != nil, let index = self.activeRequests.firstIndex(where: { $0 === pending }) {
            self.activeRequests.remove(at: index)
        }
        if let index = self.heldRequests.firstIndex(where: { $0 === pending }) {
            self.heldRequests.remove(at: index)
        }
        if self.activeRequests.isEmpty {
            self.busySince = nil
        }
        self.updateConnectionWatchdog()
    }

    private func flushHeldRequests() {
        if self.heldRequests.isEmpty {
            return
        }
        let held = self.heldRequests
        self.heldRequests.removeAll()
        for pending in held where !pending.isFinished && !pending.isCancelled {
            self.sendToEngine(pending)
        }
    }

    func handleEngineEvent(_ event: Bidalo) {
        if self.isStopped.with({ $0 }) {
            return
        }
        guard let kind = event.kind else {
            rustEngineLog("\(self.logPrefix)\(tlkLit("p7hlcywzxxiq5d472db5g6ztqplgsmqz"))\(event.rawKind)")
            return
        }
        let previousKind = self.lastEventKind
        self.lastEventKind = kind
        if kind.isServerActivity {
            self.lastHeardAt = rustEngineMonotonicNow()
        }

        switch kind {
        case .completed:
            self.handleCompleted(event)
        case .failed:
            self.handleFailed(event, previousKind: previousKind)
        case .retryDecisionRequired:
            if rustEngineFailureIsServerAnswer(code: event.code, text: event.text) {
                self.noteAnswered()
            }
            self.handleRetryDecision(event)
        case .acknowledged:
            if let pending = self.pendingById[event.requestId], !pending.isCancelled {
                pending.request.acknowledged?()
            }
        case .progress:
            if let pending = self.pendingById[event.requestId], !pending.isCancelled {
                pending.request.progress?(Float(event.value1), Int(event.value2))
            }
        case .floodWaitReported:
            break
        case .verificationRequired:
            self.handleVerificationRequired(event)
        case .authorizationRequired:
            let action = rustEngineAuthorizationRequiredAction(isMain: self.isMain)
            rustEngineImportantLog("\(self.logPrefix)\(tlkLit("f7cz2aen65tajlddv6jl5daz4omq47fkhtlrfdfhszvrlfq"))\(event.text), \(action)")
            switch action {
            case .logOut:
                self.delegate?.networkSessionAuthorizationRequired()
            case .ignore:
                break
            }
        case .softAuthReset:
            rustEngineImportantLog("\(self.logPrefix)\(tlkLit("7xcabiz64gqn4jar7lbnhsjravovq"))\(event.text)")
            if self.isMain {
                self.delegate?.networkSessionSoftAuthReset()
            }
        case .authTokenRequired:
            rustEngineImportantLog("\(self.logPrefix)\(tlkLit("p7nku7o76lja7re7zcdm62tctxlhkm25"))")
            if self.requiresForeignAuthToken {
                self.authTokenReady = false
            }
            self.workerAuthorizationRequired()
        case .temporaryKeyRejected:
            rustEngineImportantLog("\(self.logPrefix)\(tlkLit("f7li2f4a6frarmrctkxilktg3k4smvutbpqdx2oc54fxb3y"))")
            if self.runsPfs {
                return
            }
            self.handleMissingKey(rejectedKeyId: self.installedKeyId, engineStillHoldsKey: true)
        case .authKeyInvalid:
            rustEngineImportantLog("\(self.logPrefix)\(tlkLit("26cyqy7pk42aldkcmd4ueexqqed65fq"))\(event.code))")
            if self.runsPfs {
                return
            }
            let rejectedKeyId = self.installedKeyId
            self.installedKeyId = nil
            self.handleMissingKey(rejectedKeyId: rejectedKeyId, engineStillHoldsKey: false)
            self.updateConnectionWatchdog()
        case .authKeyRequired:
            self.handleAuthKeyRequired()
        case .initHashStored:
            self.updateContextInitializationHash(event.text)
        case .initHashCleared:
            self.updateContextInitializationHash(nil)
        case .updatesReset:
            rustEngineLog("\(self.logPrefix) updates reset")
            for sink in self.sinks {
                sink.networkSessionDidReset()
            }
        case .update:
            self.noteAnswered()
            self.handleUpdate(event, previousWasUpdatesReset: previousKind == .updatesReset)
        case .timeDifferenceUpdated:
            if rustEngineSharesTimeDifference(isCdn: self.isCdn) {
                self.context.state.setGlobalTimeDifference(event.value1)
            }
        case .saltsUpdated:
            self.mergeSalts(event.salts)
        case .pong:
            break
        case .connectionState:
            let flags = Tatefa(rawValue: event.flags)
            if self.isMain && flags.isConnected != (self.lastConnectionFlags?.isConnected ?? false) {
                rustRouteLog("\(self.logPrefix) \(flags.isConnected ? "connected" : "not connected")")
            }
            if rustEngineConnectionStateRestartsSilence(previous: self.lastConnectionFlags, current: flags) {
                self.lastHeardAt = rustEngineMonotonicNow()
            }
            self.lastConnectionFlags = flags
            self.lastEngineProxyAddress = event.text.isEmpty ? nil : event.text
            self.updateConnectionWatchdog()
            self.reportConnectionState()
        case .networkUsage:
            self.lastNetworkIsCellular = (event.flags & UInt32(MTNetworkUsageCellular)) != 0
            if let usageManager = self.usageManager {
                let interface: TlkNetworkUsageInterface = self.lastNetworkIsCellular ? .cellular : .other
                if event.integer1 > 0 {
                    usageManager.addIncomingBytes(Int(clamping: event.integer1), interface: interface)
                }
                if event.integer2 > 0 {
                    usageManager.addOutgoingBytes(Int(clamping: event.integer2), interface: interface)
                }
            }
        case .addressResult:
            let index = Int(clamping: event.integer1)
            if index >= 0 && index < self.schemes.count {
                let scheme = self.schemes[index]
                if event.code != 0 {
                    self.context.state.reportTransportSchemeSuccess(datacenterId: self.datacenterId, scheme: scheme)
                } else {
                    self.context.state.reportTransportSchemeFailure(datacenterId: self.datacenterId, scheme: scheme)
                }
            }
        case .authKeyCreated:
            if self.runsPfs {
                self.handleEngineMadeKey(event)
            } else {
                rustEngineImportantLog("\(self.logPrefix)\(tlkLit("sw7yu4zkjctxlhssn5kwcsjegx6626d4gz7xrhmuubdsxoou6yv7i3vdsxwtgsr4oh34xuov"))")
            }
        case .temporaryKeyBound:
            rustEngineLog("\(self.logPrefix)\(tlkLit("p7h3uzghxxkadxmdq3g5q5rtrliheoc5"))")
            if self.runsPfs, let keyId = self.installedKeyId {
                self.registry.noteBound(datacenterId: self.datacenterId, keyId: keyId, at: rustEngineMonotonicNow())
            }
        case .temporaryKeyBindFailed:
            rustEngineImportantLog("\(self.logPrefix)\(tlkLit("ot3gtkrhtyzdauvs6prulda7gg4qdod6qp3z3x7bhis2rbk5bkbhu3or"))\(event.code) \(event.text)")
            if self.runsPfs, let keyId = self.installedKeyId, rustEngineKeyProbeOutcome(code: event.code, text: event.text) == .keyUnknown {
                self.registry.noteRefusedBind(datacenterId: self.datacenterId, keyId: keyId, at: rustEngineMonotonicNow())
            }
        case .permanentKeyInvalid:
            rustEngineImportantLog("\(self.logPrefix) the server does not know the permanent key \(self.installedKeyId.map(String.init) ?? "none")")
            self.handlePermanentKeyInvalid()
        case .temporaryKeyInUse:
            self.handleTemporaryKeyInUse(event)
        case .temporaryKeyDropped:
            self.handleTemporaryKeyDropped(event)
        case .routeMemoryChanged, .connectivityConfig, .helloStats, .relayLedger, .relayLimit:
            break
        case .authKeyCreationFailed:
            rustEngineLog("\(self.logPrefix)\(tlkLit("xw4zbbr54sbv3pkilq2cvmfnugtzby275oidu77a4t6a"))\(event.text)")
        case .transportFlood:
            rustEngineLog("\(self.logPrefix)\(tlkLit("lzguaiirimqwwm2sdywyryxbn23i7io736vss"))")
        case .connectionDropped:
            let drop = Detukemuv(reason: event.text, answered: (event.flags & 1) != 0, age: event.value1)
            rustEngineLog("\(self.logPrefix)\(tlkLit("gs6ukgloq6q6ivcqzus64f37jewwp2skdu"))\(drop.reason), answered \(drop.answered), after \(drop.age) s")
            for observer in self.dropObservers {
                observer(drop)
            }
        case .closed:
            if self.isDraining {
                self.finishDrain()
            }
        case .released:
            self.handleReleased(event)
        }
    }

    private func responseInfo(_ event: Bidalo) -> Rezudut {
        return Rezudut(timestamp: event.value1, networkType: self.lastNetworkIsCellular ? 1 : 0, duration: event.value2)
    }

    private func handleCompleted(_ event: Bidalo) {
        self.noteAnswered()
        guard let pending = self.pendingById[event.requestId] else {
            return
        }
        self.pendingById.removeValue(forKey: event.requestId)
        pending.isInEngine = false
        if pending.isCancelled || pending.isFinished {
            self.finish(pending)
            return
        }
        let info = self.responseInfo(event)
        let data = event.payload ?? Data()
        if let result = pending.request.parse(data) {
            rustEngineLog("\(self.logPrefix) completed #\(event.requestId)")
            self.finish(pending)
            pending.request.completed(.success(Zivefamo(result: result, info: info)))
        } else {
            self.handleParseFailure(pending, info: info)
        }
    }

    private func handleParseFailure(_ pending: Kinetilu, info: Rezudut) {
        rustEngineImportantLog("\(self.logPrefix) response for #\(pending.engineId) \(pending.request.shortMetadata.description)\(tlkLit("p7mla7g3w2da5qeoq3cnql3drhgxim25"))")
        self.invalidateInitialization()
        let errorContext = pending.errorState.applyParseFailure()
        let gateAllowsRetry = pending.errorState.parseFailures < Rupatovi.maxAttempts && pending.request.shouldContinueAfterError(Gerafabum(floodWaitSeconds: errorContext.floodWaitSeconds, floodWaitErrorText: errorContext.floodWaitErrorText, internalServerErrorCount: errorContext.internalServerErrorCount))
        if pending.isCancelled || pending.isFinished {
            return
        }
        if Rupatovi.shouldResubmit(parseFailures: pending.errorState.parseFailures, gateAllowsRetry: gateAllowsRetry) {
            pending.errorState.didResubmit()
            pending.resubmitTimer?.invalidate()
            let timer = TlkReactive.Timer(timeout: Rupatovi.retryDelay, repeat: false, completion: { [weak self, weak pending] in
                guard let self = self, let pending = pending else {
                    return
                }
                pending.resubmitTimer = nil
                if pending.isFinished || pending.isCancelled || self.isStopped.with({ $0 }) {
                    return
                }
                self.sendToEngine(pending)
            }, queue: self.queue)
            pending.resubmitTimer = timer
            timer.start()
        } else {
            self.finish(pending)
            pending.request.completed(.failure(Kemevana(error: TlkRpcError(errorCode: Rupatovi.errorCode, errorDescription: Rupatovi.errorText), info: info)))
        }
    }

    /// The server answered under the installed key (a call's result, cancelled or not, a server error other
    /// than a `401`, an update): evidence for the logout check that the server knows it (`Moripi`).
    private func noteAnswered() {
        self.lastCompletedKeyId = self.installedKeyId
        self.lastCompletedAt = rustEngineMonotonicNow()
    }

    private func handleFailed(_ event: Bidalo, previousKind: Tutitifav?) {
        if rustEngineFailureIsServerAnswer(code: event.code, text: event.text) {
            self.noteAnswered()
        }
        guard let pending = self.pendingById[event.requestId] else {
            return
        }
        self.pendingById.removeValue(forKey: event.requestId)
        pending.isInEngine = false
        if pending.isCancelled || pending.isFinished {
            self.finish(pending)
            return
        }
        rustEngineLog("\(self.logPrefix) failed #\(event.requestId) \(event.code) \(event.text)")
        if rustEngineKeepsWaitingAfterLostAnswer(code: event.code, text: event.text) {
            rustEngineImportantLog("\(self.logPrefix) #\(event.requestId)\(tlkLit("zk4rpf2jolgnge7oceevverlzjg72hgtw5ncvsuoqvkfos7nwgw2h2czosxnj5miu7ju7ykm46dkmu3co37j7h6hwfe5hfi"))")
            self.finish(pending)
            return
        }
        if rustEngineResubmitsAfterKeyRotation(code: event.code, text: event.text) {
            let errorContext = pending.errorState.applyServerError()
            if pending.request.shouldContinueAfterError(Gerafabum(floodWaitSeconds: errorContext.floodWaitSeconds, floodWaitErrorText: errorContext.floodWaitErrorText, internalServerErrorCount: errorContext.internalServerErrorCount)) && !pending.isCancelled && !pending.isFinished {
                if self.verifyingRequests.removeValue(forKey: event.requestId) != nil {
                    pending.releaseResources()
                }
                pending.errorState.didResubmit()
                rustEngineLog("\(self.logPrefix) #\(event.requestId)\(tlkLit("nkkdaew6yv5v6twlsi5mb4yhr625637f4mxv3ng4tmddfhul2rgofmp646dah5i"))")
                self.sendToEngine(pending)
                return
            }
        }
        if !self.isMain && previousKind != .authTokenRequired && rustEngineWorkerShouldTransferAuthToken(code: event.code, text: event.text) {
            rustEngineImportantLog("\(self.logPrefix)\(tlkLit("gsuukbllq6ylat22ybqoge3vlv6tnpsbdu"))\(event.text)")
            self.workerAuthorizationRequired()
        }
        self.finish(pending)
        pending.request.completed(.failure(Kemevana(error: TlkRpcError(errorCode: event.code, errorDescription: event.text), info: self.responseInfo(event))))
    }

    private func handleRetryDecision(_ event: Bidalo) {
        guard let engine = self.engine else {
            return
        }
        guard let pending = self.pendingById[event.requestId], !pending.isCancelled, !pending.isFinished else {
            mt_session_decide_retry(engine, self.handle, event.requestId, 0)
            return
        }
        let floodWaitText = rustEngineOptionalText(event.text2)
        let errorContext = pending.errorState.applyRetryDecision(floodWaitSeconds: event.integer1, floodWaitErrorText: floodWaitText, serverErrors: event.integer2)
        let retryable = rustEngineRetryDecisionIsRetryable(code: event.code, floodWaitText: floodWaitText)
        let retry = retryable && pending.request.shouldContinueAfterError(Gerafabum(floodWaitSeconds: errorContext.floodWaitSeconds, floodWaitErrorText: errorContext.floodWaitErrorText, internalServerErrorCount: errorContext.internalServerErrorCount))
        rustEngineLog("\(self.logPrefix) #\(event.requestId) \(event.code) \(event.text): \(retry ? "retry" : "fail")")
        mt_session_decide_retry(engine, self.handle, event.requestId, retry ? 1 : 0)
    }

    private func handleVerificationRequired(_ event: Bidalo) {
        guard let engine = self.engine else {
            return
        }
        guard let kind = Lelinavob(rawValue: event.code) else {
            return
        }
        let requestId = event.requestId
        guard let pending = self.pendingById[requestId], !pending.isCancelled, !pending.isFinished else {
            mt_session_fail_request(engine, self.handle, requestId, Lelinavob.failureCode, MTString(data: nil, length: 0))
            return
        }
        pending.releaseResources()

        let verification: TlkNetVerification
        switch kind {
        case .apns:
            rustEngineImportantLog("\(self.logPrefix) #\(requestId)\(tlkLit("xwvibazavwnf3n2ipyladaxzx2wyzks74ondo3xnwgza"))")
            verification = .apns(nonce: event.text)
        case .recaptcha:
            // No reCAPTCHA in Telenok (owner hub 15533): the call fails at once and sign-in offers another way.
            rustEngineImportantLog("\(self.logPrefix) #\(requestId) requires reCAPTCHA, not supported: \(kind.failureErrorText)")
            let arena = Lozilabel()
            withExtendedLifetime(arena) {
                mt_session_fail_request(engine, self.handle, requestId, Lelinavob.failureCode, arena.string(kind.failureErrorText))
            }
            return
        }
        self.verifyingRequests[requestId] = pending
        let nonce = event.text
        let queue = self.queue
        let resolved = Atomic<Bool>(value: false)

        let resolve: (String?) -> Void = { [weak self] value in
            queue.async {
                guard let self = self, let engine = self.engine, !resolved.swap(true) else {
                    return
                }
                guard let pending = self.verifyingRequests.removeValue(forKey: requestId) else {
                    return
                }
                pending.releaseResources()
                if pending.isFinished || pending.isCancelled {
                    return
                }
                let arena = Lozilabel()
                withExtendedLifetime(arena) {
                    mt_session_resolve_apns(engine, self.handle, requestId, arena.string(nonce), arena.string(value))
                }
            }
        }
        let fail: () -> Void = { [weak self] in
            queue.async {
                guard let self = self, let engine = self.engine, !resolved.swap(true) else {
                    return
                }
                guard let pending = self.verifyingRequests.removeValue(forKey: requestId) else {
                    return
                }
                pending.releaseResources()
                if pending.isFinished || pending.isCancelled {
                    return
                }
                rustEngineImportantLog("\(self.logPrefix) #\(requestId)\(tlkLit("7rdua53awxoujaacdnxkzhjxwhioqo4toxmwufy5eduierb4gy"))\(kind.failureErrorText)")
                let arena = Lozilabel()
                withExtendedLifetime(arena) {
                    mt_session_fail_request(engine, self.handle, requestId, Lelinavob.failureCode, arena.string(kind.failureErrorText))
                }
            }
        }

        let timer = TlkReactive.Timer(timeout: Lelinavob.timeout, repeat: false, completion: {
            fail()
        }, queue: queue)
        pending.verificationTimer = timer
        timer.start()

        // A nil answer is the caller's "no verification": the server gets an empty secret or token, as with
        // MtProtoKit when no verifier was set; a request that never answers ends with the timer.
        pending.verificationCancel = self.context.verify(verification, completion: { value in
            resolve(value)
        })
    }

    private func handleUpdate(_ event: Bidalo, previousWasUpdatesReset: Bool) {
        guard let data = event.payload else {
            return
        }
        if previousWasUpdatesReset && rustEngineIsUpdatesTooLong(data) {
            return
        }
        if self.sinks.isEmpty {
            return
        }
        guard let message = self.context.serialization.parseMessage(data) else {
            rustEngineLog("\(self.logPrefix)\(tlkLit("2othc7dlt4xsqyif7etr5fynyw3hj2dd6yrrabaxwo5sqexime3hvr3jxwcqg63k"))\(data.count) bytes")
            return
        }
        for sink in self.sinks {
            sink.networkSessionDidReceive(message: message)
        }
    }

    private func workerAuthorizationRequired() {
        if self.isMain {
            return
        }
        self.context.state.updateAuthToken(nil, datacenterId: self.datacenterId)
        self.context.auth.authTokenRequired(datacenterId: self.datacenterId, authToken: self.requiredAuthToken, masterDatacenterId: self.requiredAuthToken != nil ? self.masterDatacenterId : 0)
    }

    private func applyPaused() {
        guard let engine = self.engine, self.handle != 0 else {
            return
        }
        let paused = self.externallyPaused || self.holdForReplacementKey || self.holdForUnsupportedProxy
        if paused != self.appliedPaused {
            self.appliedPaused = paused
            mt_session_set_paused(engine, self.handle, paused ? 1 : 0)
        }
    }

    private func resetConnection() {
        guard let engine = self.engine, self.handle != 0, !self.appliedPaused else {
            return
        }
        mt_session_set_paused(engine, self.handle, 1)
        mt_session_set_paused(engine, self.handle, 0)
    }

    private func handleAuthKeyRequired() {
        self.installedKeyId = nil
        self.updateConnectionWatchdog()
        if let authInfo = self.context.state.authInfo(datacenterId: self.datacenterId, selector: self.keySelector), authInfo.authKeyId != self.rejectedKeyId {
            self.install(authInfo)
            return
        }
        if self.awaitingKey {
            return
        }
        self.awaitingKey = true
        rustEngineLog("\(self.logPrefix)\(tlkLit("otrwdljxtyzdauva6t2elgiupsubxptx2hs5rtnenn3kxccrawjxcjor"))\(self.selector.rawValue))")
        if !self.externallyPaused {
            self.requestAwaitedKey()
        }
    }

    private func handleMissingKey(rejectedKeyId: Int64?, engineStillHoldsKey: Bool) {
        if self.runsPfs {
            return
        }
        let selector = self.selector
        let selectorIsEphemeral = selector == .ephemeralMain || selector == .ephemeralMedia
        let action = rustEngineMissingKeyAction(isCdn: self.isCdn, requiresForeignAuthToken: self.requiresForeignAuthToken, selectorIsEphemeral: selectorIsEphemeral)
        rustEngineImportantLog("\(self.logPrefix)\(tlkLit("lzkfwmymle7wgyknlmzmrlp5n75mf347qlqca"))\(selector.rawValue): \(action)")
        switch action {
        case let .dropAndRequire(isCdn):
            self.dropAndRequireKey(isCdn: isCdn, rejectedKeyId: rejectedKeyId, engineStillHoldsKey: engineStillHoldsKey)
        case .removeTokenDropAndRequire:
            self.context.state.updateAuthToken(nil, datacenterId: self.datacenterId)
            if self.authTokenReady {
                self.authTokenReady = false
                if let engine = self.engine, self.handle != 0 {
                    mt_session_set_auth_token_ready(engine, self.handle, 0)
                }
            }
            self.dropAndRequireKey(isCdn: false, rejectedKeyId: rejectedKeyId, engineStillHoldsKey: engineStillHoldsKey)
        case .checkIfLoggedOut:
            self.context.auth.checkIfLoggedOut(datacenterId: self.datacenterId)
        }
    }

    /// The engine's binds say the server no longer knows the permanent key (a session terminated from
    /// another device, a key the server dropped). On another datacenter the key and its authorization
    /// token are made anew. On the home datacenter, refused binds alone are no verdict: a server can refuse
    /// fresh temporary keys for a while and still know the permanent one, and a logout wipes the account's
    /// local data. The report starts the coordinator's `checkIfLoggedOut` only while this engine's actions are
    /// its factory (`rustEngineStartLogoutCheck`, decided on the state's queue). Its probe is then
    /// `Ranebes`'s, and the probe's refusal counts only with the account registry's evidence
    /// (`rustEnginePermanentKeyUnknownDenial`): this report, the probe's own `ENCRYPTED_MESSAGE_INVALID`, and no
    /// answer, update or accepted bind under the key within the last day. Even then, the account is logged out
    /// only if a call under the permanent key itself gets `AuthKeyInvalid`. While another engine's actions run
    /// (or none), the report starts nothing. Until then the session waits, reported as updating, and keeps
    /// binding. A key installed into
    /// the session less than a minute ago, since the session last had none (any key but the one it was
    /// created with, until `AuthKeyRequired` or the context dropping the key clears it), is left alone:
    /// the engine reports a key it just got only after it kept failing past that, so the report is about
    /// the key it replaced.
    private func handlePermanentKeyInvalid() {
        guard self.runsPfs, let keyId = self.installedKeyId else {
            return
        }
        switch rustEnginePermanentKeyReportAction(draining: self.isDraining, keyAge: rustEngineMonotonicNow() - self.installedKeyAt, immunity: Lunezap.permanentKeyImmunity) {
        case .leaveToReplacement:
            rustEngineImportantLog("\(self.logPrefix)\(tlkLit("5slx56fzlrg3k4il565yrrqaow34ul6rggjdqs3ck6ofbpwjjp2oopilthzy4wrb2qjv5wucna2dboxivmo2wetfd6jtawaxqebzrioa3qka"))")
            return
        case .keepYoungKey:
            rustEngineLog("\(self.logPrefix)\(tlkLit("kteql6o3sf7kqkz2c2zy3irxdt3y4b6cubvhb3bcwx2jf264ggeqh3hcgvzm2wadf2j54d3s2txvr5hfha2wug2ft4fmmsfs5snonxbhujyxdiddwfma"))")
            return
        case .handle:
            break
        }
        if self.requiresForeignAuthToken || self.importsAuthorization {
            if self.requiresForeignAuthToken {
                self.context.state.updateAuthToken(nil, datacenterId: self.datacenterId)
            }
            if self.authTokenReady && self.requiresForeignAuthToken {
                self.authTokenReady = false
                if let engine = self.engine, self.handle != 0 {
                    mt_session_set_auth_token_ready(engine, self.handle, 0)
                }
            }
            self.dropAndRequireKey(isCdn: false, rejectedKeyId: keyId, engineStillHoldsKey: true, selector: .persistent)
        } else {
            rustEngineStartLogoutCheck(context: self.context, registry: self.registry, datacenterId: self.datacenterId, keyId: keyId, reportedAt: rustEngineMonotonicNow(), logPrefix: self.logPrefix)
        }
    }

    private func dropAndRequireKey(isCdn: Bool, rejectedKeyId: Int64?, engineStillHoldsKey: Bool, selector explicitSelector: TlkAuthKeySelector? = nil) {
        let context = self.context
        let datacenterId = self.datacenterId
        let selector = explicitSelector ?? self.selector
        if let rejectedKeyId = rejectedKeyId {
            self.rejectedKeyId = rejectedKeyId
        }
        self.awaitingKey = true
        if engineStillHoldsKey {
            self.holdForReplacementKey = true
            self.applyPaused()
            self.reportConnectionState()
        }
        let queue = self.queue
        context.state.perform { [weak self] in
            if let rejectedKeyId = rejectedKeyId, let current = context.state.authInfo(datacenterId: datacenterId, selector: selector), current.authKeyId != rejectedKeyId {
                queue.async {
                    self?.contextAuthInfoUpdated(datacenterId: datacenterId, authInfo: current, selector: selector)
                }
                return
            }
            context.state.updateAuthInfo(nil, datacenterId: datacenterId, selector: selector)
            context.auth.authInfoRequired(datacenterId: datacenterId, isCdn: isCdn, selector: selector, allowUnboundEphemeralKeys: false)
        }
    }

    private func requestAwaitedKey() {
        if !self.awaitingKey {
            return
        }
        self.context.auth.authInfoRequired(datacenterId: self.datacenterId, isCdn: self.isCdn, selector: self.keySelector, allowUnboundEphemeralKeys: false)
    }

    private func install(_ authInfo: TlkAuthInfo) {
        guard let engine = self.engine, self.handle != 0 else {
            return
        }
        let arena = Lozilabel()
        guard let material = Lunezap.makeKeyMaterial(authInfo, includeInitHash: !self.runsPfs, arena: arena) else {
            rustEngineImportantLog("\(self.logPrefix)\(tlkLit("lzmeonaxca5gcoaglasjnlp5n75mf347qlqca"))\(self.keySelector.rawValue)\(tlkLit("lzivgm27ke7sincilmzzj2hnp3z4hleyqtugk"))")
            return
        }
        withExtendedLifetime(arena) {
            mt_session_set_auth_key(engine, self.handle, material.key, material.salts, material.saltCount, material.hasInitHash, material.initHash)
        }
        rustEngineLog("\(self.logPrefix)\(tlkLit("p7jlc6wdwpfazsu6q3d4q633zdkgelyz"))\(authInfo.authKeyId) selector \(self.keySelector.rawValue)")
        if self.installedKeyId != authInfo.authKeyId {
            self.installedKeyAt = rustEngineMonotonicNow()
        }
        self.installedKeyId = authInfo.authKeyId
        self.awaitingKey = false
        self.rejectedKeyId = nil
        if self.runsPfs {
            self.offerStoredTemporaryKey()
        }
        if self.requiresForeignAuthToken {
            mt_session_set_auth_token_ready(engine, self.handle, self.authTokenReady ? 1 : 0)
        }
        if self.holdForReplacementKey {
            self.holdForReplacementKey = false
            self.applyPaused()
            self.reportConnectionState()
        }
        self.flushHeldRequests()
        if !self.externallyPaused {
            self.ensureAuthToken()
        }
        self.updateConnectionWatchdog()
    }

    private var keySelector: TlkAuthKeySelector {
        return self.runsPfs ? .persistent : self.selector
    }

    private func handleEngineMadeKey(_ event: Bidalo) {
        guard let key = event.payload, key.count == 256 else {
            return
        }
        let keyId = Lunezap.authKeyId(key)
        switch rustEngineCreatedKeyKind(flags: event.flags) {
        case .temporary:
            self.madeTemporaryKey = (keyId, key, event.integer1)
        case .permanent, nil:
            rustEngineImportantLog("\(self.logPrefix)\(tlkLit("kvwzmvmjoguo4lsg5owr3hunrlztodf2ln43fcpws37nnzgfpmrwarlwhoe4k"))\(keyId) ignored")
        }
    }

    private func handleTemporaryKeyInUse(_ event: Bidalo) {
        let keyId = event.integer1
        let adopted = (event.flags & 1) != 0
        self.temporaryKeyId = keyId
        rustEngineLog("\(self.logPrefix)\(tlkLit("f7iisgeo6f5av5txwwp3jeaz4wmre6nmhtjqjt5hze7f3fq"))\(keyId)\(adopted ? " from the context" : "")")
        guard !adopted, !self.isDraining else {
            return
        }
        guard let made = self.madeTemporaryKey, made.keyId == keyId else {
            self.markContextKeyBound(keyId: keyId, permanentKeyId: Int64(bitPattern: event.requestId), datacenterOfKey: event.code)
            return
        }
        self.madeTemporaryKey = nil
        guard event.code == Int32(self.obfuscationDatacenterId) else {
            rustEngineLog("\(self.logPrefix) temporary key \(keyId)\(tlkLit("zzmy6wxhs3sunjfr3z3aotnvfmsq"))\(event.code), not kept for \(self.obfuscationDatacenterId)")
            return
        }
        let permanentKeyId = Int64(bitPattern: event.requestId)
        guard permanentKeyId != 0, permanentKeyId == self.installedKeyId else {
            return
        }
        let state = self.context.state
        let validUntil = rustEngineLocalValidUntil(serverExpiry: event.integer2, timeDifference: state.globalTimeDifference())
        let info = Zupuri(keyId: keyId, validUntil: validUntil, boundTo: permanentKeyId)
        let authInfo = TlkAuthInfo(authKey: made.key, authKeyId: keyId, validUntilTimestamp: validUntil, saltSet: [Lunezap.freshSalt(made.salt, serverTime: state.globalTime())], boundTo: permanentKeyId)
        let datacenterId = self.datacenterId
        let selector = self.selector
        state.perform {
            let stored = state.authInfo(datacenterId: datacenterId, selector: selector).map(Lunezap.temporaryKeyInfo)
            if rustEngineStoresTemporaryKey(stored: stored, made: info) {
                state.updateAuthInfo(authInfo, datacenterId: datacenterId, selector: selector)
            }
        }
    }

    /// A stored temporary key whose binding was unknown that the engine bound to the installed permanent key:
    /// the stored copy says so from now on, so that later sessions take it without binding it again.
    private func markContextKeyBound(keyId: Int64, permanentKeyId: Int64, datacenterOfKey: Int32) {
        guard permanentKeyId != 0, permanentKeyId == self.installedKeyId, datacenterOfKey == Int32(self.obfuscationDatacenterId) else {
            return
        }
        let state = self.context.state
        let datacenterId = self.datacenterId
        let selector = self.selector
        state.perform {
            state.modifyAuthInfo(datacenterId: datacenterId, selector: selector, authKeyId: keyId) { stored in
                if stored.boundTo != nil {
                    return stored
                }
                var updated = stored
                updated.boundTo = permanentKeyId
                return updated
            }
        }
    }

    private func handleTemporaryKeyDropped(_ event: Bidalo) {
        let keyId = event.integer1
        rustEngineImportantLog("\(self.logPrefix)\(tlkLit("t7abd7bi7jnha3eufqwblop534f43ipu62kzn2hh6yf35kvkaz4zo64aqwbkoi226w6q"))\(keyId)")
        if self.temporaryKeyId == keyId {
            self.temporaryKeyId = nil
        }
        let state = self.context.state
        let datacenterId = self.datacenterId
        let selector = self.selector
        state.perform {
            if let stored = state.authInfo(datacenterId: datacenterId, selector: selector), stored.authKeyId == keyId {
                state.updateAuthInfo(nil, datacenterId: datacenterId, selector: selector)
            }
        }
    }

    private func contextPermanentKeyUpdated(_ authInfo: TlkAuthInfo?) {
        guard let authInfo = authInfo else {
            guard self.installedKeyId != nil, let engine = self.engine, self.handle != 0 else {
                return
            }
            rustEngineImportantLog("\(self.logPrefix) the permanent key was removed from the account")
            self.installedKeyId = nil
            self.temporaryKeyId = nil
            mt_session_set_auth_key(engine, self.handle, MTBytes(data: nil, length: 0), nil, 0, 0, MTString(data: nil, length: 0))
            self.updateConnectionWatchdog()
            return
        }
        if authInfo.authKeyId != self.installedKeyId {
            self.install(authInfo)
        }
    }

    private func storedTemporaryKey() -> TlkAuthInfo? {
        guard let stored = self.context.state.authInfo(datacenterId: self.datacenterId, selector: self.selector) else {
            return nil
        }
        let offered = rustEngineOffersTemporaryKey(stored: Lunezap.temporaryKeyInfo(stored), permanentKeyId: self.installedKeyId, now: Int32(clamping: Int64(Date().timeIntervalSince1970)), minimumLifetime: Lunezap.temporaryKeyMinimumLifetime)
        return offered ? stored : nil
    }

    private func offerStoredTemporaryKey() {
        if let stored = self.storedTemporaryKey(), stored.authKeyId != self.temporaryKeyId {
            self.offerTemporaryKey(stored)
        }
    }

    private func offerTemporaryKey(_ authInfo: TlkAuthInfo) {
        guard let engine = self.engine, self.handle != 0 else {
            return
        }
        let info = Lunezap.temporaryKeyInfo(authInfo)
        guard rustEngineOffersTemporaryKey(stored: info, permanentKeyId: self.installedKeyId, now: Int32(clamping: Int64(Date().timeIntervalSince1970)), minimumLifetime: Lunezap.temporaryKeyMinimumLifetime) else {
            return
        }
        let arena = Lozilabel()
        guard var temporaryKey = Lunezap.makeTemporaryKey(authInfo, timeDifference: self.context.state.globalTimeDifference(), arena: arena) else {
            return
        }
        withExtendedLifetime(arena) {
            mt_session_offer_temporary_key(engine, self.handle, &temporaryKey)
        }
        rustEngineLog("\(self.logPrefix)\(tlkLit("lzlfijq2ii2gaykslmtjjyx4npsn5leardvsa"))\(authInfo.authKeyId)")
    }

    private func ensureAuthToken() {
        guard self.requiresForeignAuthToken, !self.authTokenReady, let requiredAuthToken = self.requiredAuthToken else {
            return
        }
        if self.context.state.authToken(datacenterId: self.datacenterId) == requiredAuthToken {
            self.markAuthTokenReady()
            return
        }
        if self.externallyPaused {
            return
        }
        rustEngineLog("\(self.logPrefix)\(tlkLit("nkatubwyqbuuyrwmtm5nj2axqltyw5hg4nqrhjoz3iocjfm6zepolmpivlgqf3y"))\(self.masterDatacenterId)")
        self.context.auth.authTokenRequired(datacenterId: self.datacenterId, authToken: requiredAuthToken, masterDatacenterId: self.masterDatacenterId)
    }

    private func markAuthTokenReady() {
        if self.authTokenReady {
            return
        }
        self.authTokenReady = true
        rustEngineLog("\(self.logPrefix)\(tlkLit("zzhzwxnp3pye3kxu2y4qocfqfr6a"))")
        if let engine = self.engine, self.handle != 0 {
            mt_session_set_auth_token_ready(engine, self.handle, 1)
        }
    }

    func contextAuthInfoUpdated(datacenterId: Int, authInfo: TlkAuthInfo?, selector: TlkAuthKeySelector) {
        if self.isStopped.with({ $0 }) || datacenterId != self.datacenterId {
            return
        }
        if self.runsPfs {
            if selector == .persistent {
                self.contextPermanentKeyUpdated(authInfo)
            } else if selector == self.selector, let authInfo = authInfo, authInfo.authKeyId != self.temporaryKeyId {
                self.offerTemporaryKey(authInfo)
            }
            return
        }
        if selector != self.selector {
            return
        }
        if self.awaitingKey {
            if let authInfo = authInfo, authInfo.authKeyId != self.rejectedKeyId {
                self.install(authInfo)
            }
            return
        }
        guard let installedKeyId = self.installedKeyId else {
            return
        }
        if authInfo == nil {
            rustEngineImportantLog("\(self.logPrefix)\(tlkLit("lzmeonaxca5gcoaglasjnlp5n75mf347qlqca"))\(selector.rawValue) was removed from the account")
            self.rejectedKeyId = installedKeyId
            self.awaitingKey = true
            self.holdForReplacementKey = true
            self.applyPaused()
            self.reportConnectionState()
        }
    }

    func contextAuthTokenUpdated(datacenterId: Int, authToken: Int64?) {
        if self.isStopped.with({ $0 }) || datacenterId != self.datacenterId {
            return
        }
        guard let requiredAuthToken = self.requiredAuthToken, requiredAuthToken == authToken else {
            return
        }
        self.markAuthTokenReady()
    }

    func contextAuthInfoRequestFailed(datacenterId: Int, selector: TlkAuthKeySelector) {
        if self.isStopped.with({ $0 }) || datacenterId != self.datacenterId || selector != self.keySelector {
            return
        }
        if self.awaitingKey && !self.externallyPaused {
            self.requestAwaitedKey()
        }
    }

    func contextAuthTokenTransferFailed(datacenterId: Int) {
        if self.isStopped.with({ $0 }) || datacenterId != self.datacenterId {
            return
        }
        if !self.externallyPaused {
            self.ensureAuthToken()
        }
    }

    func contextTransportSchemesUpdated(datacenterId: Int, shouldReset: Bool) {
        if self.isStopped.with({ $0 }) || datacenterId != self.datacenterId {
            return
        }
        self.requestedSchemes = false
        self.refreshSchemes()
    }

    func contextApiEnvironmentUpdated(_ apiEnvironment: TlkApiEnvironment) {
        if self.isStopped.with({ $0 }) {
            return
        }
        guard let engine = self.engine, self.handle != 0 else {
            return
        }
        let previous = self.apiEnvironment
        self.apiEnvironment = apiEnvironment

        let arena = Lozilabel()
        var environment = Lunezap.makeEnvironment(apiEnvironment, layer: Lunezap.currentLayer(self.context), arena: arena)
        let noopData = self.context.serialization.requestNoop()
        var noop = RustEngineFFIRequest()
        noop.id = self.runtime.nextRequestId()
        noop.body = arena.bytes(noopData)
        noop.flags = rustEngineNoopFlags(withoutUpdates: !self.isMain || apiEnvironment.disableUpdates)
        noop.expected_response_size = 0
        noop.invoke_after = 0
        withExtendedLifetime(arena) {
            mt_session_update_environment(engine, self.handle, &environment, &noop)
        }

        let proxyChanged = previous.proxySettings != apiEnvironment.proxySettings
        if proxyChanged {
            let unsupported = (apiEnvironment.proxySettings?.webProxy ?? false) && !self.runtime.carriesWebProxy
            rustEngineImportantLog("\(self.logPrefix) proxy changed\(unsupported ? " to a WEB proxy, which this engine cannot carry: staying disconnected" : "")")
            if unsupported {
                self.holdForUnsupportedProxy = true
                self.applyPaused()
            }
            let proxyArena = Lozilabel()
            var proxy = Lunezap.makeProxy(apiEnvironment.proxySettings, arena: proxyArena)
            withExtendedLifetime(proxyArena) {
                mt_session_set_proxy(engine, self.handle, &proxy)
            }
            self.refreshSchemes()
            if !unsupported {
                self.holdForUnsupportedProxy = false
                self.applyPaused()
            }
            self.reportConnectionState()
        } else if previous.langPackCode != apiEnvironment.langPackCode {
            self.resetConnection()
        }
    }

    private func refreshSchemes() {
        guard let engine = self.engine, self.handle != 0 else {
            return
        }
        let schemes = Lunezap.loadSchemes(context: self.context, datacenterId: self.datacenterId, isMedia: self.isMedia, apiEnvironment: self.apiEnvironment)
        if schemes.isEmpty {
            // `loadSchemes` found no address: `TlkNetState` asked its listeners to discover some.
            self.requestedSchemes = true
        } else {
            self.requestedSchemes = false
        }
        let fingerprint = Lunezap.fingerprint(schemes)
        if fingerprint == self.addressFingerprint {
            return
        }
        self.schemes = schemes
        self.addressFingerprint = fingerprint
        var selector = self.selector
        var obfuscationDatacenterId = self.obfuscationDatacenterId
        if let preferForMedia = schemes.first?.address.preferForMedia {
            selector = Lunezap.authInfoSelector(context: self.context, isCdn: self.isCdn, preferForMedia: preferForMedia)
            obfuscationDatacenterId = rustEngineObfuscationDatacenterId(datacenterId: self.datacenterId, isTestingEnvironment: self.context.isTestingEnvironment, preferForMedia: preferForMedia, reviewServer: self.context.state.serverPublicKeysOverride != nil)
        }
        let suspended = (selector != self.selector || obfuscationDatacenterId != self.obfuscationDatacenterId) && !self.appliedPaused
        if suspended {
            mt_session_set_paused(engine, self.handle, 1)
        }
        if obfuscationDatacenterId != self.obfuscationDatacenterId {
            self.obfuscationDatacenterId = obfuscationDatacenterId
            mt_session_set_obfuscation_dc_id(engine, self.handle, obfuscationDatacenterId)
        }
        let arena = Lozilabel()
        let addresses = Lunezap.makeAddresses(schemes, arena: arena)
        withExtendedLifetime(arena) {
            mt_session_set_addresses(engine, self.handle, arena.array(addresses), addresses.count)
        }
        rustEngineLog("\(self.logPrefix) addresses updated: \(fingerprint.joined(separator: ", "))")
        if selector != self.selector {
            self.switchSelector(to: selector)
        }
        if suspended && !self.appliedPaused {
            mt_session_set_paused(engine, self.handle, 0)
        }
    }

    private func switchSelector(to selector: TlkAuthKeySelector) {
        rustEngineImportantLog("\(self.logPrefix)\(tlkLit("7riecyl3w3dvjbafkjwk3szwxskk4j4tntmwwfycfltyattugy"))\(self.selector.rawValue) to \(selector.rawValue)")
        self.selector = selector
        if self.runsPfs {
            self.temporaryKeyId = nil
            self.madeTemporaryKey = nil
            self.offerStoredTemporaryKey()
            return
        }
        self.rejectedKeyId = nil
        if let authInfo = self.context.state.authInfo(datacenterId: self.datacenterId, selector: selector) {
            self.install(authInfo)
            return
        }
        self.awaitingKey = true
        self.holdForReplacementKey = true
        self.applyPaused()
        self.reportConnectionState()
        self.updateConnectionWatchdog()
        rustEngineLog("\(self.logPrefix)\(tlkLit("otrwdljxtyzdauva6t2elgiupsubxptx2hs5rtnenn3kxccrawjxcjor"))\(selector.rawValue))")
        if !self.externallyPaused {
            self.requestAwaitedKey()
        }
    }

    private func invalidateInitialization() {
        if let engine = self.engine, self.handle != 0 {
            mt_session_invalidate_initialization(engine, self.handle)
        }
        self.updateContextInitializationHash("")
    }

    /// The initConnection hash the engine last sent under the session's key (nil: none), kept with the key so
    /// that a later session sends initConnection again only when the environment changed.
    private func updateContextInitializationHash(_ hash: String?) {
        guard let keyId = self.runsPfs ? self.temporaryKeyId : self.installedKeyId else {
            return
        }
        let state = self.context.state
        let datacenterId = self.datacenterId
        let selector = self.selector
        state.perform {
            state.modifyAuthInfo(datacenterId: datacenterId, selector: selector, authKeyId: keyId) { authInfo in
                var updated = authInfo
                updated.apiInitializationHash = hash
                return updated
            }
        }
    }

    private func mergeSalts(_ salts: [Pokebo]) {
        guard let keyId = self.runsPfs ? self.temporaryKeyId : self.installedKeyId else {
            return
        }
        var saltInfos: [TlkSaltInfo] = []
        for salt in salts {
            if let range = rustEngineMessageIdRange(salt) {
                saltInfos.append(TlkSaltInfo(salt: salt.salt, firstValidMessageId: range.first, lastValidMessageId: range.last))
            }
        }
        if saltInfos.isEmpty {
            return
        }
        let state = self.context.state
        let datacenterId = self.datacenterId
        let selector = self.selector
        state.perform {
            let timestamp = state.globalTime()
            state.modifyAuthInfo(datacenterId: datacenterId, selector: selector, authKeyId: keyId) { authInfo in
                return authInfo.merging(saltSet: saltInfos, timestamp: timestamp)
            }
        }
    }

    private func resetConnectionWatchdogBackoff() {
        self.connectionWatchdogDelay = Lunezap.connectionWatchdogInitialDelay
    }

    private func updateConnectionWatchdog() {
        let isHealthy = self.lastConnectionFlags.map { $0.isConnected && (!$0.isUpdatingConnectionContext || $0.isAwaitingKeyBinding) } ?? false
        if isHealthy {
            if self.connectionProblemsReported, let scheme = self.schemes.first {
                self.context.transportSchemeWorks(datacenterId: self.datacenterId, scheme: scheme)
            }
            self.connectionProblemsReported = false
            self.resetConnectionWatchdogBackoff()
            self.connectionWatchdog?.invalidate()
            self.connectionWatchdog = nil
            return
        }
        let wantsConnection = !self.isDraining && !self.appliedPaused && self.installedKeyId != nil && !self.schemes.isEmpty && (self.isMain || !self.activeRequests.isEmpty) && self.runtime.isNetworkAvailable
        if !wantsConnection {
            self.connectionWatchdog?.invalidate()
            self.connectionWatchdog = nil
            return
        }
        if self.connectionWatchdog != nil {
            return
        }
        let delay = self.connectionWatchdogDelay
        let timer = TlkReactive.Timer(timeout: delay, repeat: false, completion: { [weak self] in
            guard let self = self else {
                return
            }
            self.connectionWatchdog = nil
            if self.isStopped.with({ $0 }) {
                return
            }
            self.connectionProblemsReported = true
            self.connectionWatchdogDelay = min(delay * 2.0, Lunezap.connectionWatchdogMaxDelay)
            guard let scheme = self.schemes.first else {
                return
            }
            rustEngineImportantLog("\(self.logPrefix)\(tlkLit("zzaiccnvt33vflx7zn6fkc56hisq"))\(Int(delay))\(tlkLit("6rwnoerikfbr7ergybgmqjx35hscbc7dhu4kvy4bktf3rybxikspbqrxqeda"))")
            self.context.transportSchemeFailed(datacenterId: self.datacenterId, scheme: scheme)
            self.updateConnectionWatchdog()
        }, queue: self.queue)
        self.connectionWatchdog = timer
        timer.start()
    }

    private func reportConnectionState() {
        guard self.isMain, let delegate = self.delegate else {
            return
        }
        let state: Mukebofad
        if !self.externallyPaused && (self.holdForReplacementKey || self.holdForUnsupportedProxy) {
            state = Mukebofad(
                isNetworkAvailable: self.runtime.isNetworkAvailable,
                isConnected: false,
                isUpdatingConnectionContext: false,
                isPerformingServiceTasks: false,
                proxyAddress: self.apiEnvironment.proxySettings?.ip,
                proxyHasConnectionIssues: self.holdForUnsupportedProxy
            )
        } else if let flags = self.lastConnectionFlags {
            var proxyAddress: String?
            if let engineProxyAddress = self.lastEngineProxyAddress {
                proxyAddress = self.apiEnvironment.proxySettings?.ip ?? engineProxyAddress
            }
            state = Mukebofad(
                isNetworkAvailable: flags.isNetworkAvailable,
                isConnected: flags.isConnected,
                isUpdatingConnectionContext: flags.isUpdatingConnectionContext,
                isPerformingServiceTasks: flags.isPerformingServiceTasks,
                proxyAddress: proxyAddress,
                proxyHasConnectionIssues: flags.proxyHasConnectionIssues
            )
        } else {
            return
        }
        if state == self.lastReportedState {
            return
        }
        self.lastReportedState = state
        delegate.networkSessionConnectionStateChanged(state)
    }
}

struct Tipino {
    let key: MTBytes
    let salts: UnsafePointer<MTSaltEntry>?
    let saltCount: Int
    let hasInitHash: UInt8
    let initHash: MTString
}

extension Lunezap {
    static func currentLayer(_ context: TlkNetAccount) -> Int32 {
        return context.serialization.currentLayer
    }

    static func authKeyId(_ key: Data) -> Int64 {
        let hash = TlkWireHash.sha1(key)
        var keyId: Int64 = 0
        _ = withUnsafeMutableBytes(of: &keyId) { buffer in
            hash.copyBytes(to: buffer, from: hash.count - 8 ..< hash.count)
        }
        return keyId
    }

    fileprivate static func freshSalt(_ salt: Int64, serverTime: Double) -> TlkSaltInfo {
        let now = Int64(serverTime)
        return TlkSaltInfo(salt: salt, firstValidMessageId: now << 32, lastValidMessageId: (now + 29 * 60) << 32)
    }

    fileprivate static func temporaryKeyInfo(_ authInfo: TlkAuthInfo) -> Zupuri {
        return Zupuri(keyId: authInfo.authKeyId, validUntil: authInfo.validUntilTimestamp, boundTo: authInfo.boundTo)
    }

    fileprivate static func makeTemporaryKey(_ authInfo: TlkAuthInfo, timeDifference: Double, arena: Lozilabel) -> MTTemporaryKey? {
        guard let material = Lunezap.makeKeyMaterial(authInfo, includeInitHash: true, arena: arena) else {
            return nil
        }
        return MTTemporaryKey(
            key: material.key,
            expires_at: rustEngineServerExpiry(validUntil: authInfo.validUntilTimestamp, timeDifference: timeDifference),
            bound_to: authInfo.boundTo ?? 0,
            salts: material.salts,
            salt_count: material.saltCount,
            has_init_hash: material.hasInitHash,
            init_hash: material.initHash
        )
    }

    static func makeKeyMaterial(_ authInfo: TlkAuthInfo, includeInitHash: Bool, arena: Lozilabel) -> Tipino? {
        guard authInfo.authKey.count == 256 else {
            return nil
        }
        var salts: [MTSaltEntry] = []
        for saltInfo in authInfo.saltSet {
            let salt = rustEngineSalt(salt: saltInfo.salt, firstValidMessageId: saltInfo.firstValidMessageId, lastValidMessageId: saltInfo.lastValidMessageId)
            salts.append(MTSaltEntry(salt: salt.salt, valid_since: salt.validSince, valid_until: salt.validUntil))
        }
        let initHash = includeInitHash ? authInfo.apiInitializationHash : nil
        return Tipino(
            key: arena.bytes(authInfo.authKey),
            salts: arena.array(salts),
            saltCount: salts.count,
            hasInitHash: initHash != nil ? 1 : 0,
            initHash: arena.string(initHash)
        )
    }

    fileprivate static func authInfoSelector(context: TlkNetAccount, isCdn: Bool, preferForMedia: Bool) -> TlkAuthKeySelector {
        if isCdn || !context.state.useTempAuthKeys {
            return .persistent
        }
        return preferForMedia ? .ephemeralMedia : .ephemeralMain
    }

    /// The datacenter's addresses in the engine's connection order; empty when none is known yet, and then
    /// `TlkNetState` has asked its listeners to discover some.
    static func loadSchemes(context: TlkNetAccount, datacenterId: Int, isMedia: Bool, apiEnvironment: TlkApiEnvironment) -> [TlkTransportScheme] {
        let state = context.state
        let schemes = state.transportSchemes(datacenterId: datacenterId, media: isMedia, enforceMedia: false, isProxy: apiEnvironment.proxySettings != nil)
        if schemes.isEmpty {
            return []
        }
        let isIpv6 = schemes.map { $0.address.isIpv6 }
        var preferredIndex: Int?
        if let preferred = state.chooseTransportScheme(datacenterId: datacenterId, schemes: schemes) {
            preferredIndex = schemes.firstIndex(of: preferred)
        }
        var allowIpv6 = false
        let ipv6Schemes = schemes.filter { $0.address.isIpv6 }
        if !ipv6Schemes.isEmpty {
            allowIpv6 = state.chooseTransportScheme(datacenterId: datacenterId, schemes: ipv6Schemes) != nil
        }
        return rustEngineAddressOrder(isIpv6: isIpv6, preferredIndex: preferredIndex, allowIpv6: allowIpv6).map { schemes[$0] }
    }

    static func fingerprint(_ schemes: [TlkTransportScheme]) -> [String] {
        return schemes.map { scheme in
            let address = scheme.address
            return "\(address.ip):\(address.port)\(address.secret != nil ? "+s" : "")\(address.preferForMedia ? "+m" : "")"
        }
    }

    /// `simulatedBlock` (DEBUG `TELENOK_SIMULATE_BLOCK`, RustRouteDebug): every address goes nowhere, the port stays.
    static func makeAddresses(_ schemes: [TlkTransportScheme], arena: Lozilabel, simulatedBlock: Bool = RustRouteDebug.simulatesBlock) -> [MTAddress] {
        return schemes.map { scheme in
            let address = scheme.address
            var host: String? = address.ip.isEmpty ? address.host : address.ip
            if simulatedBlock, let current = host {
                host = RustRouteDebug.blockedHost(current)
            }
            return MTAddress(host: arena.string(host), port: address.port, secret: arena.bytes(address.secret))
        }
    }

    static var webEndpointOverride: (host: String, port: UInt16, path: String, wsPath: String, address: String)?

    static func setWebEndpoint(engine: OpaquePointer, handle: MTSessionHandle, isTestingEnvironment: Bool) {
        guard let override = Lunezap.webEndpointOverride else {
            mt_session_use_telegram_web(engine, handle, isTestingEnvironment ? 1 : 0)
            return
        }
        let arena = Lozilabel()
        var endpoint = MTWebEndpoint(host: arena.string(override.host), port: override.port, path: arena.string(override.path), address: arena.string(override.address), ws_path: arena.string(override.wsPath))
        withExtendedLifetime(arena) {
            mt_session_set_web_endpoint(engine, handle, &endpoint)
        }
    }

    static func makeProxy(_ settings: TlkProxySettings?, arena: Lozilabel) -> MTProxy {
        var proxy = MTProxy()
        proxy.kind = UInt8(MTProxyKindNone)
        guard let settings = settings else {
            return proxy
        }
        proxy.host = arena.string(settings.ip)
        proxy.port = settings.port
        if settings.webProxy {
            proxy.kind = UInt8(MTProxyKindWeb)
            proxy.secret = arena.bytes(settings.secret)
        } else if let secret = settings.secret {
            proxy.kind = UInt8(MTProxyKindMTProxy)
            proxy.secret = arena.bytes(secret)
        } else {
            proxy.kind = UInt8(MTProxyKindSocks5)
            proxy.username = arena.string(settings.username)
            proxy.password = arena.string(settings.password)
        }
        return proxy
    }

    static func makeEnvironment(_ apiEnvironment: TlkApiEnvironment, layer: Int32, arena: Lozilabel) -> MTEnvironment {
        var environment = MTEnvironment()
        environment.layer = layer
        environment.api_id = apiEnvironment.apiId
        environment.device_model = arena.string(apiEnvironment.deviceModel)
        environment.system_version = arena.string(apiEnvironment.systemVersion)
        environment.app_version = arena.string(apiEnvironment.appVersion)
        environment.system_lang_code = arena.string(apiEnvironment.systemLangCode)
        environment.lang_pack = arena.string(apiEnvironment.langPack)
        environment.lang_code = arena.string(apiEnvironment.langPackCode)
        if let proxy = apiEnvironment.proxySettings, proxy.secret != nil {
            environment.has_proxy = 1
            environment.proxy_address = arena.string(proxy.ip)
            environment.proxy_port = Int32(proxy.port)
        }
        if let systemCode = apiEnvironment.systemCode {
            environment.has_params = 1
            environment.params = arena.bytes(systemCode)
        }
        environment.init_hash = arena.string(apiEnvironment.apiInitializationHash)
        environment.disable_updates = apiEnvironment.disableUpdates ? 1 : 0
        return environment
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
