import Foundation
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif
import TlkReactive
import Network
import TlkKernel
import MTHellEngineFFI
import TlkNearby
import Godaduta

/// The same wrapper over mthell (`third-party/mthell-engine`): its log lines say which library ran.
let rustEngineLogTag = "MTHell"

func rustEngineLog(_ text: @autoclosure () -> String) {
    if Logger.isNetworkLoggingEnabled {
        Logger.shared.log(rustEngineLogTag, text())
    }
}

func rustEngineImportantLog(_ text: String) {
    Logger.shared.log(rustEngineLogTag, text)
    Logger.shared.shortLog(rustEngineLogTag, text)
}

final class Kekenafes {
    private let pointer: UnsafeMutablePointer<os_unfair_lock>

    init() {
        self.pointer = UnsafeMutablePointer<os_unfair_lock>.allocate(capacity: 1)
        self.pointer.initialize(to: os_unfair_lock())
    }

    deinit {
        self.pointer.deinitialize(count: 1)
        self.pointer.deallocate()
    }

    func lock() {
        os_unfair_lock_lock(self.pointer)
    }

    func unlock() {
        os_unfair_lock_unlock(self.pointer)
    }
}

/// Receives the events of one engine session on its mailbox's queue.
protocol Lanakig: AnyObject {
    func handleEngineEvent(_ event: Bidalo)
}

final class Vuvubusar {
    let queue: Tafomefe
    private let lock = Kekenafes()
    private weak var session: Lanakig?
    private var isAttached = false
    private var pending: [Bidalo] = []
    private var isDrainScheduled = false

    init(queue: Tafomefe) {
        self.queue = queue
    }

    func attach(_ session: Lanakig) {
        self.lock.lock()
        self.session = session
        self.isAttached = true
        let schedule = !self.pending.isEmpty && !self.isDrainScheduled
        if schedule {
            self.isDrainScheduled = true
        }
        self.lock.unlock()
        if schedule {
            self.queue.async {
                self.drain()
            }
        }
    }

    func post(_ event: Bidalo) {
        self.lock.lock()
        self.pending.append(event)
        let schedule = self.isAttached && !self.isDrainScheduled
        if schedule {
            self.isDrainScheduled = true
        }
        self.lock.unlock()
        if schedule {
            self.queue.async {
                self.drain()
            }
        }
    }

    private func drain() {
        self.lock.lock()
        let events = self.pending
        self.pending = []
        self.isDrainScheduled = false
        let session = self.session
        self.lock.unlock()
        guard let session = session else {
            return
        }
        for event in events {
            session.handleEngineEvent(event)
        }
    }
}

private func rustEngineEventCallback(context: UnsafeMutableRawPointer?, session: MTSessionHandle, event: UnsafePointer<MTEvent>?) {
    guard let event = event else {
        return
    }
    let copied = Bidalo(event)
    guard let context = context else {
        return
    }
    let runtime = Unmanaged<Pivonepep>.fromOpaque(context).takeUnretainedValue()
    runtime.dispatch(handle: session, event: copied)
}

private func rustEngineLogCallback(context: UnsafeMutableRawPointer?, level: Int32, message: MTString) {
    // Errors, warnings and info only (debug lines are per packet): the route lines go to stderr as `[ROUTE]`.
    if level <= 2 {
        let text = rustEngineString(message)
        if rustRouteIsRouteLine(text) {
            rustRouteLog(text)
        }
    }
    if level > 1 && !Logger.isNetworkLoggingEnabled {
        return
    }
    let text = rustEngineString(message)
    if level <= 1 {
        Logger.shared.log(rustEngineLogTag, text)
        Logger.shared.shortLog(rustEngineLogTag, text)
    } else {
        Logger.shared.log(rustEngineLogTag, text)
    }
}

final class RustEngineExistingRuntime {
    private let lock = NSLock()
    private var value: Pivonepep?

    func with<T>(_ f: (inout Pivonepep?) -> T) -> T {
        self.lock.lock()
        defer { self.lock.unlock() }
        return f(&self.value)
    }
}

final class Pivonepep: NSObject {
    static let shared: Pivonepep? = {
        let runtime = Pivonepep()
        if runtime.engine == nil {
            rustEngineImportantLog("[MTHell] mt_engine_create failed")
            return nil
        }
        runtime.start()
        Pivonepep.existingValue.with { $0 = runtime }
        return runtime
    }()

    /// The shared runtime if something already made it; never creates one.
    static var existing: Pivonepep? {
        return Pivonepep.existingValue.with { $0 }
    }
    private static let existingValue = RustEngineExistingRuntime()

    private(set) var engine: OpaquePointer?
    private let lock = Kekenafes()
    private var wakeObserver: NSObjectProtocol?
    private var connectivityConfigObserver: NSObjectProtocol?
    private var mailboxes: [MTSessionHandle: Vuvubusar] = [:]
    /// Whether the device has a usable path (MtProtoKit's `MTNetworkAvailability` before; plan 1.1 step 3).
    private let availabilityMonitor = NWPathMonitor()
    private var lastReportedAvailability: Bool?
    private var isNetworkAvailableValue: Bool = true
    private let networkQueue = DispatchQueue(label: "me.telenok.MTProtoRust.network")
    private var networkWatcher: Felefoz?
    private var streamHost: AnyObject?
    private var carrierStreams: Vepuvozat?
    private var carrierStreamIds = Set<UInt64>()
    private var networkKey: Data?
    /// The App Store review server's network runs here (OD-363, `leavePublicRoutesOut`): its sessions go direct to our
    /// server, the public MTProxies of the connectivity config (they lead to Telegram's DCs) sit out every race.
    private let leavesPublicRoutesOut = Atomic<Bool>(value: false)
    /// Phones nearby (OD-355): the air, while the switch is on (iOS only).
    private var nearbyLink: AnyObject?
    private var nearbyStreamIds = Set<UInt64>()
    private var nearbyObserver: NSObjectProtocol?
    private var nearbyForegroundObservers: [NSObjectProtocol] = []
    private var pathSatisfied = true
    private var nearbyRoutes: [TlkNearbyPeers.Peer] = []
    /// Phones with Telenok the air sees (any distance); under `lock`, read by the sheet's counters.
    private var nearbyNeighbourCount = 0
    private var lastAvailability: TlkNearbyAvailability?
    private var unresolvedRoutersSince: [String: Double] = [:]
    private static let routerResolveWait: Double = 2.0

    private override init() {
        super.init()

        rustEngineVerifyAssumptions()

        let abiVersion = mt_engine_abi_version()
        if abiVersion != 6 {
            rustEngineImportantLog("\(tlkLit("52d3arrak63htoccpaavsbzwglqp2jllhrrwtcur6rdsd7w45u5lyd4kxg2gkrrjnty5nwur"))\(abiVersion)")
            return
        }
        self.engine = mt_engine_create(0, Unmanaged.passUnretained(self).toOpaque(), rustEngineEventCallback, rustEngineLogCallback)
    }

    private func start() {
        // The simulated block (DEBUG, RustRouteDebug) hands the engine its own memory once the network is known.
        if let engine = self.engine, !RustRouteDebug.simulatesBlock, let memory = Buriker.storedMemory() {
            memory.withUnsafeBytes { bytes in
                mt_engine_set_route_memory(engine, MTBytes(data: bytes.baseAddress?.assumingMemoryBound(to: UInt8.self), length: bytes.count))
            }
        }
        // The connectivity config kept from an earlier launch; without it the engine starts on the
        // list built into it and fetches a fresh one itself.
        if let engine = self.engine, let config = RustConnectivityConfig.stored() {
            config.withUnsafeBytes { bytes in
                mt_engine_set_connectivity_config(engine, MTBytes(data: bytes.baseAddress?.assumingMemoryBound(to: UInt8.self), length: bytes.count))
            }
            // Installs from before the copy for the app extensions get one now (a no-op in an extension).
            RustConnectivityConfig.share(config)
        }
        // A config the feed's inline fallback brought while our HTTPS does not answer (TelenokFeed,
        // TelenokFeedFallback: already verified there and kept under the same key); the engine verifies it again
        // and takes it only when it is newer.
        self.connectivityConfigObserver = NotificationCenter.default.addObserver(forName: Notification.Name("TelenokConnectivityConfigOffered"), object: nil, queue: nil, using: { [weak self] notification in
            guard let engine = self?.engine, let config = notification.object as? Data else {
                return
            }
            config.withUnsafeBytes { bytes in
                mt_engine_set_connectivity_config(engine, MTBytes(data: bytes.baseAddress?.assumingMemoryBound(to: UInt8.self), length: bytes.count))
            }
            RustConnectivityConfig.share(config)
        })
        self.networkQueue.sync {
            self.applyNetworkKey()
        }
        let networkWatcher = Felefoz(queue: self.networkQueue, changed: { [weak self] in
            self?.applyNetworkKey()
        })
        self.networkQueue.sync {
            self.networkWatcher = networkWatcher
        }
        networkWatcher.start()
        if let engine = self.engine {
            if #available(macOS 10.14, iOS 12.0, *) {
                self.streamHost = Dodobo(engine: engine)
            }
            self.carrierStreams = Vepuvozat(engine: engine)
            var callbacks = rustStreamHostCallbacks()
            mt_engine_set_stream_host(engine, &callbacks)
        }
        self.availabilityMonitor.pathUpdateHandler = { [weak self] path in
            guard let self = self else {
                return
            }
            let available = path.status == .satisfied
            self.pathSatisfied = available
            self.applyNearby()
            if self.lastReportedAvailability == available {
                return
            }
            self.lastReportedAvailability = available
            self.networkAvailabilityChanged(networkIsAvailable: available)
        }
        self.configureNearby()
        #if os(iOS)
        // The sheet's counters (OD-355): today's relay ledger and the phones around, read when the sheet asks.
        TlkNearby.statusProvider = { [weak self] in
            return self?.nearbyStatus() ?? TlkNearbyStatus(enabled: TlkNearby.isEnabled(), throughNeighbours: false)
        }
        #endif
        self.nearbyObserver = NotificationCenter.default.addObserver(forName: TlkNearby.changedNotification, object: nil, queue: nil, using: { [weak self] _ in
            self?.configureNearby()
        })
        self.availabilityMonitor.start(queue: self.networkQueue)
        #if canImport(AppKit)
        let engine = self.engine
        self.wakeObserver = NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.didWakeNotification, object: nil, queue: nil, using: { [weak self] _ in
            guard let engine = engine else {
                return
            }
            self?.updateNetworkKey()
            rustEngineImportantLog(tlkLit("pdhcyxv4juqwlmvwdkyb5hox47iug5lwud3iiurhfwtnyqaekkq7qhnbl2dywlkccr3qtqvsz3yvxi5iiy"))
            mt_engine_reset_connections(engine)
        })
        #endif
        #if os(iOS)
        // iOS suspends the Wi-Fi listener and throttles the Bluetooth advertiser in the background and does not bring
        // them back on its own; without this the relay phone stays undiscoverable until the app is restarted (OD-355).
        // Guarded by os(iOS) (not canImport(UIKit)) so it exactly parallels RustNearbyLink's own #if os(iOS) and is not
        // referenced on tvOS/watchOS where UIKit also imports but the link does not exist.
        self.nearbyForegroundObservers = [UIApplication.didBecomeActiveNotification, UIApplication.willEnterForegroundNotification].map { name in
            NotificationCenter.default.addObserver(forName: name, object: nil, queue: nil, using: { [weak self] _ in
                guard let self = self, TlkNearby.isEnabled() else {
                    return
                }
                (self.nearbyLink as? RustNearbyLink)?.refresh()
            })
        }
        #endif
    }

    var isNetworkAvailable: Bool {
        self.lock.lock()
        let value = self.isNetworkAvailableValue
        self.lock.unlock()
        return value
    }

    func nextRequestId() -> UInt64 {
        guard let engine = self.engine else {
            return 0
        }
        return mt_engine_next_request_id(engine)
    }

    func createSession(setup: UnsafePointer<MTSessionSetup>, mailbox: Vuvubusar) -> MTSessionHandle {
        guard let engine = self.engine else {
            return 0
        }
        self.lock.lock()
        let handle = mt_session_create(engine, setup)
        if handle != 0 {
            self.mailboxes[handle] = mailbox
        }
        self.lock.unlock()
        return handle
    }

    func destroySession(handle: MTSessionHandle) {
        guard let engine = self.engine, handle != 0 else {
            return
        }
        self.lock.lock()
        self.mailboxes.removeValue(forKey: handle)
        self.lock.unlock()
        mt_session_destroy(engine, handle)
    }

    /// WEB proxies go over the WEB proxy carrier, which this engine drives itself.
    var carriesWebProxy: Bool {
        return self.carrierStreams != nil
    }

    private func isCarrierStream(_ stream: UInt64) -> Bool {
        self.lock.lock()
        defer {
            self.lock.unlock()
        }
        return self.carrierStreamIds.contains(stream)
    }

    func openStream(_ stream: UInt64, host: String, port: UInt16, serverName: String?, alpn: [String], carrierKind: UInt8) {
        let carrier = carrierKind == UInt8(MTStreamCarrierWeb)
        #if os(iOS)
        if carrierKind == UInt8(MTStreamCarrierNearby) {
            if let link = self.nearbyLink as? RustNearbyLink {
                self.lock.lock()
                self.nearbyStreamIds.insert(stream)
                self.lock.unlock()
                link.open(stream: stream, peer: host)
            } else if let engine = self.engine {
                "nearby off".withCString { pointer in
                    mt_stream_closed(engine, stream, MTString(data: pointer, length: strlen(pointer)))
                }
            }
            return
        }
        #endif
        if carrier, let carrierStreams = self.carrierStreams {
            self.lock.lock()
            self.carrierStreamIds.insert(stream)
            self.lock.unlock()
            carrierStreams.open(stream: stream)
        } else if !carrier, #available(macOS 10.14, iOS 12.0, *), let streamHost = self.streamHost as? Dodobo {
            streamHost.open(stream: stream, host: host, port: port, serverName: serverName, alpn: alpn)
        } else if let engine = self.engine {
            "unavailable".withCString { pointer in
                mt_stream_closed(engine, stream, MTString(data: pointer, length: strlen(pointer)))
            }
        }
    }

    private func nearbyStream(_ stream: UInt64) -> AnyObject? {
        self.lock.lock()
        defer {
            self.lock.unlock()
        }
        return self.nearbyStreamIds.contains(stream) ? self.nearbyLink : nil
    }

    func writeStream(_ stream: UInt64, data: Data) {
        #if os(iOS)
        if let link = self.nearbyStream(stream) as? RustNearbyLink {
            link.write(stream: stream, data: data)
            return
        }
        #endif
        if self.isCarrierStream(stream) {
            self.carrierStreams?.write(stream: stream, data: data)
        } else if #available(macOS 10.14, iOS 12.0, *), let streamHost = self.streamHost as? Dodobo {
            streamHost.write(stream: stream, data: data)
        }
    }

    func closeStream(_ stream: UInt64) {
        #if os(iOS)
        if let link = self.nearbyStream(stream) as? RustNearbyLink {
            self.lock.lock()
            self.nearbyStreamIds.remove(stream)
            self.lock.unlock()
            link.close(stream: stream)
            return
        }
        #endif
        self.lock.lock()
        let carrier = self.carrierStreamIds.remove(stream) != nil
        self.lock.unlock()
        if carrier {
            self.carrierStreams?.close(stream: stream)
        } else if #available(macOS 10.14, iOS 12.0, *), let streamHost = self.streamHost as? Dodobo {
            streamHost.close(stream: stream)
        }
    }

    func resumeStream(_ stream: UInt64) {
        #if os(iOS)
        if let link = self.nearbyStream(stream) as? RustNearbyLink {
            link.resume(stream: stream)
            return
        }
        #endif
        if self.isCarrierStream(stream) {
            self.carrierStreams?.resume(stream: stream)
        } else if #available(macOS 10.14, iOS 12.0, *), let streamHost = self.streamHost as? Dodobo {
            streamHost.resume(stream: stream)
        }
    }

    fileprivate func dispatch(handle: MTSessionHandle, event: Bidalo) {
        if handle == 0 {
            // Under the simulated block the memory holds its frozen public proxies: never kept.
            if event.kind == .routeMemoryChanged, let memory = event.payload, !RustRouteDebug.simulatesBlock, !self.leavesPublicRoutesOut.with({ $0 }) {
                Buriker.storeMemory(Data(memory))
            }
            if event.kind == .connectivityConfig, let config = event.payload {
                rustEngineLog("[MTProtoRust] connectivity config \(event.integer1) kept")
                rustRouteLog("connectivity config \(event.integer1) fetched and kept")
                RustConnectivityConfig.store(Data(config))
                if RustRouteDebug.simulatesBlock || self.leavesPublicRoutesOut.with({ $0 }) {
                    self.networkQueue.async { [weak self] in
                        self?.applySimulatedBlock()
                    }
                }
            }
            if event.kind == .helloStats, let window = event.payload {
                RustHelloStats.keep(Data(window))
            }
            if event.kind == .relayLedger, let ledger = event.payload {
                TlkNearby.storeLedger(Data(ledger))
                TlkNearby.statusChanged()
            }
            if event.kind == .relayLimit {
                rustEngineImportantLog("[MTHell] nearby: the allowance through neighbours is used up")
                NotificationCenter.default.post(name: TlkNearby.stateNotification, object: nil)
            }
            return
        }
        self.lock.lock()
        let mailbox = self.mailboxes[handle]
        self.lock.unlock()
        mailbox?.post(event)
    }

    private func updateNetworkKey() {
        self.networkQueue.async { [weak self] in
            self?.applyNetworkKey()
        }
    }

    private func applyNetworkKey() {
        guard let engine = self.engine else {
            return
        }
        let key = self.networkIdentityComplete() ? Buriker.currentKey(gateways: self.networkWatcher?.gateways ?? []) : Data()
        if self.networkKey == key {
            return
        }
        self.networkKey = key
        rustEngineLog("[MTProtoRust] network \(key.isEmpty ? "unknown" : key.prefix(4).map { String(format: "%02x", $0) }.joined())")
        key.withUnsafeBytes { bytes in
            mt_engine_set_network(engine, MTBytes(data: bytes.baseAddress?.assumingMemoryBound(to: UInt8.self), length: bytes.count))
        }
        if RustRouteDebug.simulatesBlock || self.leavesPublicRoutesOut.with({ $0 }) {
            self.applySimulatedBlock()
        }
    }

    /// The App Store review account's network (OD-363) talks to our own server, not to Telegram: a public MTProxy of
    /// the connectivity config carries a connection to Telegram's DC, and once one had won a race of the Telegram
    /// sign-in record in this process every session went there first, so the review server's key exchange met
    /// Telegram's keys and never ended (sim, 09.12). From the first such network on, the public proxies sit out the
    /// races of this process (the same frozen memory as the DEBUG simulated block, never kept for the next launch):
    /// the direct route goes first again. Only a process with the review account does this.
    func leavePublicRoutesOut() {
        self.networkQueue.async { [weak self] in
            guard let self, !self.leavesPublicRoutesOut.swap(true) else {
                return
            }
            self.applySimulatedBlock()
        }
    }

    /// DEBUG `TELENOK_SIMULATE_BLOCK` (RustRouteDebug): the kept config's public proxies sit out the races on this
    /// network, so a race goes direct (to nowhere) → our gateway → the DC's built-in addresses. Again on every network
    /// and every newer config. On the network queue.
    private func applySimulatedBlock() {
        guard RustRouteDebug.simulatesBlock || self.leavesPublicRoutesOut.with({ $0 }), let engine = self.engine, let key = self.networkKey, !key.isEmpty else {
            return
        }
        guard let config = RustConnectivityConfig.stored() else {
            rustRouteLog("simulated block: no connectivity config kept yet, public proxies stay in the race until one is fetched")
            return
        }
        let network = key.map { String(format: "%02x", $0) }.joined()
        guard let frozen = RustRouteDebug.frozenPublicMemory(config: config, network: network, now: Int64(Date().timeIntervalSince1970)) else {
            rustRouteLog("simulated block: the kept connectivity config has no routes to freeze")
            return
        }
        frozen.memory.withUnsafeBytes { bytes in
            mt_engine_set_route_memory(engine, MTBytes(data: bytes.baseAddress?.assumingMemoryBound(to: UInt8.self), length: bytes.count))
        }
        if RustRouteDebug.simulatesBlock {
            rustRouteLog("simulated block: direct addresses go nowhere, \(frozen.routes) public proxies left out on network \(network.prefix(8))")
        } else {
            rustRouteLog("review server: \(frozen.routes) public proxies left out on network \(network.prefix(8))")
        }
    }

    private func networkIdentityComplete() -> Bool {
        #if os(macOS)
        let unresolved = Buriker.unresolvedRouters()
        let now = ProcessInfo.processInfo.systemUptime
        self.unresolvedRoutersSince = self.unresolvedRoutersSince.filter { unresolved.contains($0.key) }
        for router in unresolved where self.unresolvedRoutersSince[router] == nil {
            self.unresolvedRoutersSince[router] = now
        }
        guard let since = self.unresolvedRoutersSince.values.max() else {
            return true
        }
        let deadline = since + Pivonepep.routerResolveWait
        if now >= deadline {
            return true
        }
        self.networkQueue.asyncAfter(deadline: .now() + (deadline - now)) { [weak self] in
            self?.applyNetworkKey()
        }
        return false
        #else
        return self.networkWatcher?.hasPath ?? false
        #endif
    }

    /// The switch (TlkNearby) changed or the engine started: the relay's settings go to the engine and the air
    /// starts or stops. On the network queue.
    private func configureNearby() {
        self.networkQueue.async { [weak self] in
            guard let self, let engine = self.engine else {
                return
            }
            #if os(iOS)
            let enabled = TlkNearby.isEnabled()
            let node = TlkNearby.nodeId()
            let ledger = TlkNearby.ledger() ?? Data()
            ledger.withUnsafeBytes { bytes in
                var config = MTRelayConfig()
                config.enabled = enabled ? 1 : 0
                config.node_id = node
                config.ledger = MTBytes(data: bytes.baseAddress?.assumingMemoryBound(to: UInt8.self), length: bytes.count)
                let _ = mt_relay_configure(engine, &config)
            }
            if enabled, self.nearbyLink == nil {
                let link = RustNearbyLink(engine: engine, node: node)
                link.peersChanged = { [weak self] routes in
                    guard let self else {
                        return
                    }
                    self.networkQueue.async {
                        self.nearbyRoutes = routes
                        self.applyNearby()
                    }
                }
                link.neighboursSeen = { [weak self] count in
                    guard let self else {
                        return
                    }
                    self.lock.lock()
                    let changed = self.nearbyNeighbourCount != count
                    self.nearbyNeighbourCount = count
                    self.lock.unlock()
                    if changed {
                        TlkNearby.statusChanged()
                    }
                }
                link.streamAccepted = { [weak self] stream in
                    guard let self else {
                        return
                    }
                    self.lock.lock()
                    self.nearbyStreamIds.insert(stream)
                    self.lock.unlock()
                }
                self.lock.lock()
                self.nearbyLink = link
                self.lock.unlock()
                link.start()
            } else if !enabled, let link = self.nearbyLink as? RustNearbyLink {
                self.lock.lock()
                self.nearbyLink = nil
                self.nearbyStreamIds.removeAll()
                self.lock.unlock()
                link.stop()
                self.nearbyRoutes = []
            }
            self.applyNearby()
            #endif
        }
    }

    /// What the engine hears from the path, the switch and the neighbours (TlkNearbyAvailability). On the network
    /// queue.
    private func applyNearby() {
        guard let engine = self.engine else {
            return
        }
        #if os(iOS)
        let enabled = self.nearbyLink != nil
        let availability = TlkNearbyAvailability(pathSatisfied: self.pathSatisfied, enabled: enabled, routes: self.nearbyRoutes.count)
        let peers = self.nearbyRoutes.map { MTNearbyPeer(node_id: $0.node, distance: $0.distance, quality: $0.quality) }
        peers.withUnsafeBufferPointer { pointer in
            mt_engine_set_nearby(engine, availability.internet ? 1 : 0, pointer.baseAddress, pointer.count)
        }
        var status = MTRelayStatus()
        let _ = mt_relay_status(engine, &status)
        (self.nearbyLink as? RustNearbyLink)?.setDistance(status.distance)
        if self.lastAvailability != availability {
            let before = self.lastAvailability
            self.lastAvailability = availability
            if before?.throughNeighbours != availability.throughNeighbours {
                rustEngineImportantLog("[MTHell] nearby: \(availability.throughNeighbours ? "through phones nearby" : "own network or none")")
                TlkNearby.isThroughNeighbours = availability.throughNeighbours
            }
            // Without a path of its own the engine still connects when neighbours carry it.
            if !self.pathSatisfied {
                mt_engine_set_network_available(engine, availability.networkAvailable ? 1 : 0)
            }
        }
        #endif
    }

    /// The sheet's counters: today's ledger from the engine (`mt_relay_status`) and the phones the air sees.
    private func nearbyStatus() -> TlkNearbyStatus {
        let enabled = TlkNearby.isEnabled()
        guard let engine = self.engine else {
            return TlkNearbyStatus(enabled: enabled, throughNeighbours: false)
        }
        var status = MTRelayStatus()
        let _ = mt_relay_status(engine, &status)
        self.lock.lock()
        let phones = self.nearbyNeighbourCount
        self.lock.unlock()
        return TlkNearbyStatus(enabled: enabled, throughNeighbours: false, phones: enabled ? phones : 0, relayed: status.given, sent: status.taken, allowance: status.allowance)
    }

    /// The air carries this device now (no network of its own, neighbours around): the connection title says so.
    var isThroughNeighbours: Bool {
        return self.lastAvailability?.throughNeighbours ?? false
    }

    private func networkAvailabilityChanged(networkIsAvailable: Bool) {
        guard let engine = self.engine else {
            return
        }
        self.lock.lock()
        self.isNetworkAvailableValue = networkIsAvailable
        self.lock.unlock()

        rustEngineImportantLog("[MTProtoRust] network availability changed: \(networkIsAvailable ? "available" : "unavailable")")
        if networkIsAvailable {
            self.updateNetworkKey()
        }
        // No path, but phones nearby carry it (OD-355): the sessions keep connecting.
        let nearby = !networkIsAvailable && (self.lastAvailability?.networkAvailable ?? false)
        mt_engine_set_network_available(engine, (networkIsAvailable || nearby) ? 1 : 0)
        if networkIsAvailable {
            mt_engine_reset_connections(engine)
        }
    }
}

private func rustEngineVerifyAssumptions() {
    assert(Seguto.automaticFloodWait == UInt32(MTRequestFlagAutomaticFloodWait))
    assert(Seguto.reportFloodWait == UInt32(MTRequestFlagReportFloodWait))
    assert(Seguto.retryServerErrors == UInt32(MTRequestFlagRetryServerErrors))
    assert(Seguto.quickAck == UInt32(MTRequestFlagQuickAck))
    assert(Seguto.progress == UInt32(MTRequestFlagProgress))
    assert(Seguto.timeoutTimer == UInt32(MTRequestFlagTimeoutTimer))
    assert(Seguto.withoutUpdates == UInt32(MTRequestFlagWithoutUpdates))
    assert(Seguto.delegateRetryDecisions == UInt32(MTRequestFlagDelegateRetryDecisions))
    assert(Zomafo.main.rawValue == UInt8(MTSessionRoleMain))
    assert(Zomafo.worker.rawValue == UInt8(MTSessionRoleWorker))
    assert(Zomafo.workerRequiringAuthToken.rawValue == UInt8(MTSessionRoleWorkerRequiringAuthToken))
    assert(Zomafo.cdn.rawValue == UInt8(MTSessionRoleCdn))
    assert(Tutitifav.retryDecisionRequired.rawValue == MTEventKindRetryDecisionRequired.rawValue)
    assert(Tutitifav.completed.rawValue == MTEventKindCompleted.rawValue)
    assert(Tutitifav.update.rawValue == MTEventKindUpdate.rawValue)
    assert(Tutitifav.connectionState.rawValue == MTEventKindConnectionState.rawValue)
    assert(Tutitifav.authKeyCreated.rawValue == MTEventKindAuthKeyCreated.rawValue)
    assert(Zukode.temporary == UInt32(MTAuthKeyCreatedTemporary))
    assert(Zukode.permanent == UInt32(MTAuthKeyCreatedPermanent))
    assert(Lelinavob.apns.rawValue == Int32(MTVerificationKindApns))
    assert(Lelinavob.recaptcha.rawValue == Int32(MTVerificationKindRecaptcha))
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
