import Foundation
import Godaduta
#if os(macOS)
import SystemConfiguration
#else
import Network
import TlkWireCrypto
#endif

enum Buriker {
    private static let saltKey = tlkLit("6cwjlab2wcdrnnqhjizcvhf4uwtyzoqx7gmdu3vkvdwq")
    static let memoryKey = tlkLit("mzagqdd6asimwta7v4j4acnpcjop3z3av5xa")

    static func currentKey(gateways: [Bamozumo] = []) -> Data {
        guard let fingerprint = rustEngineNetworkFingerprint(interfaces: Buriker.interfaces(), routers: Buriker.routers() + gateways), let salt = Buriker.salt() else {
            return Data()
        }
        var data = salt
        data.append(Data(fingerprint.utf8))
        return TlkWireHash.sha256(data).prefix(16)
    }

    static func storedMemory() -> Data? {
        return UserDefaults.standard.data(forKey: Buriker.memoryKey)
    }

    static func storeMemory(_ memory: Data) {
        UserDefaults.standard.set(memory, forKey: Buriker.memoryKey)
    }

    private static func salt() -> Data? {
        if let salt = UserDefaults.standard.data(forKey: Buriker.saltKey), salt.count == 16 {
            return salt
        }
        var salt = Data(count: 16)
        let status = salt.withUnsafeMutableBytes { buffer in
            SecRandomCopyBytes(kSecRandomDefault, 16, buffer.baseAddress!)
        }
        if status != errSecSuccess {
            return nil
        }
        UserDefaults.standard.set(salt, forKey: Buriker.saltKey)
        return salt
    }

    private static func interfaces() -> [Fizisavup] {
        var result: [Fizisavup] = []
        var list: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&list) == 0 else {
            return result
        }
        defer {
            freeifaddrs(list)
        }
        var cursor = list
        while let item = cursor {
            cursor = item.pointee.ifa_next
            let flags = Int32(item.pointee.ifa_flags)
            guard flags & IFF_UP != 0, flags & IFF_RUNNING != 0, flags & IFF_LOOPBACK == 0, let address = item.pointee.ifa_addr, let netmask = item.pointee.ifa_netmask else {
                continue
            }
            let name = String(cString: item.pointee.ifa_name)
            switch Int32(address.pointee.sa_family) {
            case AF_INET:
                let addressBytes = address.withMemoryRebound(to: sockaddr_in.self, capacity: 1) { Buriker.bytes(of: $0.pointee.sin_addr) }
                let maskBytes = netmask.withMemoryRebound(to: sockaddr_in.self, capacity: 1) { Buriker.bytes(of: $0.pointee.sin_addr) }
                result.append(Fizisavup(name: name, address: addressBytes, netmask: maskBytes))
            case AF_INET6:
                let addressBytes = address.withMemoryRebound(to: sockaddr_in6.self, capacity: 1) { Buriker.bytes(of: $0.pointee.sin6_addr) }
                result.append(Fizisavup(name: name, address: addressBytes, netmask: []))
            default:
                continue
            }
        }
        return result
    }

    private static func bytes<T>(of value: T) -> [UInt8] {
        var value = value
        return withUnsafeBytes(of: &value) { Array($0) }
    }

    static func unresolvedRouters() -> [String] {
        return Buriker.serviceRouters().filter { service in
            return service.hardware == nil && rustEngineNetworkRouterCounts(Bamozumo(interface: service.interface, address: service.router))
        }.map { "\($0.interface) \($0.router)" }.sorted()
    }

    private static func routers() -> [Bamozumo] {
        return Buriker.serviceRouters().map { service in
            if let hardware = service.hardware {
                return Bamozumo(interface: service.interface, address: "\(service.router) \(hardware)")
            }
            return Bamozumo(interface: service.interface, address: service.router)
        }
    }

    private static func serviceRouters() -> [(interface: String, router: String, hardware: String?)] {
        #if os(macOS)
        guard let store = SCDynamicStoreCreate(nil, "Telegram" as CFString, nil, nil), let keys = SCDynamicStoreCopyKeyList(store, "State:/Network/Service/[^/]+/IPv4" as CFString) as? [String] else {
            return []
        }
        return keys.compactMap { key in
            guard let service = SCDynamicStoreCopyValue(store, key as CFString) as? [String: Any], let interface = service["InterfaceName"] as? String, let router = service["Router"] as? String else {
                return nil
            }
            let hardware = (service[tlkLit("d3uy6w6suheqzwm7ylx62ttxrtgwejkk")] as? String) == router ? service[tlkLit("z4xf4ydctlhvptiz5kthawu4vemjtb6fk3lohavgyy")] as? String : nil
            return (interface, router, hardware)
        }
        #else
        return []
        #endif
    }
}

final class Felefoz {
    private let queue: DispatchQueue
    private let changed: () -> Void
    #if os(macOS)
    private var store: SCDynamicStore?
    #else
    private let monitor = NWPathMonitor()
    #endif
    private(set) var gateways: [Bamozumo] = []
    private(set) var hasPath = false

    init(queue: DispatchQueue, changed: @escaping () -> Void) {
        self.queue = queue
        self.changed = changed
    }

    deinit {
        #if os(macOS)
        if let store = self.store {
            SCDynamicStoreSetDispatchQueue(store, nil)
        }
        #else
        self.monitor.cancel()
        #endif
    }

    func start() {
        #if os(macOS)
        var context = SCDynamicStoreContext(version: 0, info: Unmanaged.passUnretained(self).toOpaque(), retain: nil, release: nil, copyDescription: nil)
        guard let store = SCDynamicStoreCreate(nil, "Telegram" as CFString, { _, _, info in
            guard let info = info else {
                return
            }
            Unmanaged<Felefoz>.fromOpaque(info).takeUnretainedValue().changed()
        }, &context) else {
            return
        }
        let keys = [tlkLit("3ueg6rtc2ohxlxqi7gawgq6xtekyjahfl2o5rn5dqe"), tlkLit("3ueg6rtc2ohxlxqi7gawgq6xtekyjahfl2o5rn5dqm")] as CFArray
        let patterns = [tlkLit("a7qgdmbgzvzrsf5s5turpe2vcwtrvl3ns7x55unldbn6doi7jgxe4iof"), tlkLit("a7qgdmbgzvzrsf5s5turpe2vcwtrvl3ns7x55unldbn6doi7jgxe4ioh"), tlkLit("q7yukfccjorpkm3afxkzccthh3frkqbwsky2yhymjogzihhk3r54s")] as CFArray
        if SCDynamicStoreSetNotificationKeys(store, keys, patterns) && SCDynamicStoreSetDispatchQueue(store, self.queue) {
            self.store = store
        }
        #else
        self.monitor.pathUpdateHandler = { [weak self] path in
            guard let self = self else {
                return
            }
            let interface = path.availableInterfaces.first?.name ?? "gateway"
            self.gateways = path.gateways.compactMap { gateway in
                guard case let .hostPort(host, _) = gateway else {
                    return nil
                }
                return Bamozumo(interface: interface, address: "\(host)")
            }
            self.hasPath = true
            self.changed()
        }
        self.monitor.start(queue: self.queue)
        #endif
    }
}

/// mthell's connection counters (`MTEventKindHelloStats`: Tepokiku windows of counters per FakeTLS hello profile and
/// route kind, no address or network id), kept until the feed sends them with its events (TelenokFeedLink, through
/// `TelenokConnectionStats` in TelenokFeedProtocol: the same key here, without the dependency). Every window gets the
/// next sequence number; the feed remembers the last one it sent and never writes this list, so a window that comes
/// while it reads is not lost. At most `maxWindows` are kept, the oldest go first.
enum RustHelloStats {
    static let key = "telenok.helloStats.v1"
    static let maxWindows = 48
    /// Larger windows are not ours.
    static let maxWindowBytes = 8 * 1024
    private static let lock = NSLock()

    static func keep(_ window: Data) {
        if window.isEmpty || window.count > RustHelloStats.maxWindowBytes {
            return
        }
        RustHelloStats.lock.lock()
        defer { RustHelloStats.lock.unlock() }
        let defaults = UserDefaults.standard
        var windows = defaults.array(forKey: RustHelloStats.key) as? [[String: Any]] ?? []
        let last = windows.last.flatMap { $0["seq"] as? Int } ?? 0
        windows.append(["seq": last + 1, "data": window])
        if windows.count > RustHelloStats.maxWindows {
            windows.removeFirst(windows.count - RustHelloStats.maxWindows)
        }
        defaults.set(windows, forKey: RustHelloStats.key)
    }
}

/// mthell's signed connectivity config (the public proxies its route planner may try): the newest
/// one the engine verified, kept between launches and handed back at start. The engine checks the
/// signature itself, so a damaged or old copy here costs nothing (it keeps its built-in list).
enum RustConnectivityConfig {
    static let key = "telenok.connectivityConfig.v1"

    /// An app extension has its own UserDefaults with nothing kept: it takes the app's copy in the App Group
    /// (`share`). The engine verifies the signature, so a damaged copy costs nothing.
    static func stored() -> Data? {
        if RustConnectivityConfig.isAppExtension {
            guard let url = RustConnectivityConfig.sharedURL() else {
                return nil
            }
            return try? Data(contentsOf: url)
        }
        return UserDefaults.standard.data(forKey: RustConnectivityConfig.key)
    }

    /// A newer config an extension's engine fetched stays with that process: the app keeps the one copy.
    static func store(_ config: Data) {
        if RustConnectivityConfig.isAppExtension {
            return
        }
        UserDefaults.standard.set(config, forKey: RustConnectivityConfig.key)
        RustConnectivityConfig.share(config)
    }

    static var isAppExtension: Bool {
        return Bundle.main.bundlePath.hasSuffix(".appex")
    }

    /// The root of the App Group container under `TelenokConnectivityConfig.sharedFileName` (TelenokFeedProtocol;
    /// the same name here, without the dependency). The group is the app's: `group.<app bundle id>`, and an
    /// extension's bundle id is the app's plus one component.
    static func sharedURL() -> URL? {
        guard var bundleId = Bundle.main.bundleIdentifier else {
            return nil
        }
        if RustConnectivityConfig.isAppExtension {
            guard let lastDot = bundleId.range(of: ".", options: .backwards) else {
                return nil
            }
            bundleId = String(bundleId[..<lastDot.lowerBound])
        }
        guard let container = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.\(bundleId)") else {
            return nil
        }
        return container.appendingPathComponent("telenok-connectivity-config.json")
    }

    /// The app extensions run mthell too (OD-342, plan 1.1 step 1), on their own UserDefaults: the app copies its
    /// kept config to the App Group container, where an extension's `stored()` reads it.
    static func share(_ config: Data) {
        if RustConnectivityConfig.isAppExtension {
            return
        }
        guard let url = RustConnectivityConfig.sharedURL() else {
            return
        }
        if let current = try? Data(contentsOf: url), current == config {
            return
        }
        do {
            try config.write(to: url, options: .atomic)
        } catch {
            rustEngineLog("[MTProtoRust] connectivity config: no copy for the app extensions: \(error)")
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
