import Foundation
import TlkNetContext

/// Backup address discovery in Swift, in place of MTContext's `_beginBackupAddressDiscoveryWithDelay:` with
/// MtProtoKit's `MTBackupAddressSignals.fetchBackupIps` (OD-342, plan 1.1 step 3):
///
/// - a connection to a datacenter failed (`transportFailed`, MTContext's `invalidateTransportScheme…`): a run
///   starts after 20 s (5 s in «blocked mode», `TlkNetworkSettings.reducedBackupDiscoveryTimeout`, or without
///   network settings), unless one is already scheduled or running;
/// - a connection works again (`transportWorks`, `revalidateTransportScheme…`): the scheduled or running one ends;
/// - `beginExplicit` (an account starts up) ends the current one and starts at once.
///
/// A run asks every config source at once (DNS over HTTPS, CloudKit); the first config valid at the server time
/// wins. Then `help.getConfig` goes to its addresses one by one, 5 s apart, all still running; the first
/// answer's `dc_options` replace the datacenters' address lists in `TlkNetState` where they differ (with the
/// schemes reset), and the run ends. A run that gets no config or no answer just ends; the next failure starts
/// another.
public final class TlkBackupAddressDiscovery: @unchecked Sendable {
    public typealias Cancel = @Sendable () -> Void
    /// Fetches a backup config; completes once (nil: nothing usable) and is not called after its cancel.
    public typealias ConfigSource = @Sendable (_ completion: @escaping @Sendable (TlkBackupConfig?) -> Void) -> Cancel
    /// Asks `help.getConfig` at a backup address (an mthell session to just that address, without the proxy);
    /// completes once with the `dc_options` per datacenter, or nil on failure.
    public typealias ConfigFetch = @Sendable (_ address: TlkBackupAddress, _ completion: @escaping @Sendable ([Int: [TlkDatacenterAddress]]?) -> Void) -> Cancel
    public typealias Schedule = @Sendable (_ delay: Double, _ block: @escaping @Sendable () -> Void) -> Void

    /// The delay after a failure, normally and in «blocked mode».
    public static let failureDelay: Double = 20.0
    public static let reducedFailureDelay: Double = 5.0
    /// Between `help.getConfig` attempts at successive backup addresses.
    public static let addressStagger: Double = 5.0

    /// Touched only on `state.queue`.
    private final class Run: @unchecked Sendable {
        let id: Int
        var cancels: [Cancel] = []
        var pendingSources = 0
        var pendingFetches = 0
        var config: TlkBackupConfig?

        init(id: Int) {
            self.id = id
        }

        func cancelAll() {
            let cancels = self.cancels
            self.cancels.removeAll()
            for cancel in cancels {
                cancel()
            }
        }
    }

    public let state: TlkNetState
    private let sources: [ConfigSource]
    private let fetchConfig: ConfigFetch
    private let schedule: Schedule
    private var nextId = 0
    private var current: Run?

    public init(state: TlkNetState, sources: [ConfigSource], fetchConfig: @escaping ConfigFetch, schedule: Schedule? = nil) {
        self.state = state
        self.sources = sources
        self.fetchConfig = fetchConfig
        let queue = state.queue
        self.schedule = schedule ?? { delay, block in
            queue.asyncAfter(deadline: .now() + delay, execute: block)
        }
    }

    /// Whether a run is scheduled or running (tests, diagnostics).
    public var isActive: Bool {
        return self.state.performSync { self.current != nil }
    }

    public func transportFailed() {
        self.state.perform {
            let reduced = self.state.apiEnvironment.networkSettings?.reducedBackupDiscoveryTimeout ?? true
            self.begin(delay: reduced ? TlkBackupAddressDiscovery.reducedFailureDelay : TlkBackupAddressDiscovery.failureDelay)
        }
    }

    public func transportWorks() {
        self.state.perform {
            self.end()
        }
    }

    public func beginExplicit() {
        self.state.perform {
            self.end()
            self.begin(delay: 0.0)
        }
    }

    // MARK: - Run (on state.queue)

    private func begin(delay: Double) {
        if self.current != nil {
            return
        }
        self.nextId += 1
        let run = Run(id: self.nextId)
        self.current = run
        if delay > 0.0 {
            self.schedule(delay) { [weak self] in
                guard let self = self else {
                    return
                }
                self.state.perform {
                    self.askSources(run)
                }
            }
        } else {
            self.askSources(run)
        }
    }

    private func end() {
        guard let run = self.current else {
            return
        }
        self.current = nil
        run.cancelAll()
    }

    private func isCurrent(_ run: Run) -> Bool {
        return self.current === run
    }

    private func askSources(_ run: Run) {
        guard self.isCurrent(run), run.config == nil else {
            return
        }
        if self.sources.isEmpty {
            self.end()
            return
        }
        run.pendingSources = self.sources.count
        for source in self.sources {
            // A source may answer inline, and its answer may end the run: the rest are not asked then.
            guard self.isCurrent(run), run.config == nil else {
                return
            }
            let cancel = source({ [weak self] config in
                guard let self = self else {
                    return
                }
                self.state.perform {
                    self.sourceAnswered(run, config: config)
                }
            })
            if self.isCurrent(run) && run.config == nil {
                run.cancels.append(cancel)
            } else {
                cancel()
            }
        }
    }

    private func sourceAnswered(_ run: Run, config: TlkBackupConfig?) {
        guard self.isCurrent(run), run.config == nil else {
            return
        }
        run.pendingSources -= 1
        let serverTime = Int32(clamping: Int64(self.state.globalTime()))
        if let config = config, config.isValid(at: serverTime), !config.addresses.isEmpty {
            run.config = config
            run.cancelAll()
            self.fetchConfigs(run, config: config)
        } else if run.pendingSources <= 0 {
            self.end()
        }
    }

    private func fetchConfigs(_ run: Run, config: TlkBackupConfig) {
        run.pendingFetches = config.addresses.count
        for (index, address) in config.addresses.enumerated() {
            let start: @Sendable () -> Void = { [weak self] in
                guard let self = self else {
                    return
                }
                self.state.perform { [self] in
                    guard self.isCurrent(run) else {
                        return
                    }
                    let cancel = self.fetchConfig(address, { [weak self] addresses in
                        guard let self = self else {
                            return
                        }
                        self.state.perform {
                            self.configFetched(run, addresses: addresses)
                        }
                    })
                    if self.isCurrent(run) {
                        run.cancels.append(cancel)
                    } else {
                        cancel()
                    }
                }
            }
            if index == 0 {
                start()
            } else {
                self.schedule(TlkBackupAddressDiscovery.addressStagger * Double(index), start)
            }
        }
    }

    private func configFetched(_ run: Run, addresses: [Int: [TlkDatacenterAddress]]?) {
        guard self.isCurrent(run) else {
            return
        }
        run.pendingFetches -= 1
        if let addresses = addresses {
            TlkBackupAddressDiscovery.apply(addresses, to: self.state)
            self.end()
        } else if run.pendingFetches <= 0 {
            self.end()
        }
    }

    /// `applyAddressList:toContext:`: compared with what the datacenter uses now (learned, else seed); only a
    /// different list is stored, with the schemes reset. Returns the datacenters that changed.
    @discardableResult
    public static func apply(_ addresses: [Int: [TlkDatacenterAddress]], to state: TlkNetState) -> [Int] {
        var updated: [Int] = []
        for (datacenterId, list) in addresses.sorted(by: { $0.key < $1.key }) {
            let addressSet = TlkDatacenterAddressSet(addressList: list)
            if state.addressSet(datacenterId: datacenterId) != addressSet {
                state.updateAddressSet(addressSet, datacenterId: datacenterId, forceUpdateSchemes: true)
                updated.append(datacenterId)
            }
        }
        return updated
    }

    // MARK: - Sources

    /// The DNS-over-HTTPS source (`TlkBackupDNS`) over `session`.
    public static func dnsSource(isTestingEnvironment: Bool, accessHostOverride: String?, phoneNumber: String?, session: URLSession = .shared) -> ConfigSource {
        return { completion in
            let name = TlkBackupDNS.name(isTestingEnvironment: isTestingEnvironment, accessHostOverride: accessHostOverride)
            guard let url = TlkBackupDNS.resolveURL(name: name) else {
                completion(nil)
                return {}
            }
            let task = session.dataTask(with: url) { data, _, error in
                if error != nil {
                    // A cancelled task reports `cancelled` here; its run is gone already and ignores it.
                    completion(nil)
                    return
                }
                guard let data = data, let blob = TlkBackupDNS.configBlob(fromResponse: data) else {
                    completion(nil)
                    return
                }
                completion(TlkBackupConfig.decode(blob, phoneNumber: phoneNumber ?? ""))
            }
            task.resume()
            return {
                task.cancel()
            }
        }
    }
}
