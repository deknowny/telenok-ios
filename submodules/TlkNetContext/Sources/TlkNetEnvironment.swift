import Foundation

/// A proxy the account connects through: MtProtoKit's `MTSocksProxySettings` in Swift (OD-342, plan 1.1
/// step 3). SOCKS5 has a username/password, MTProxy a secret (`dd`/`ee` prefix included, as the wire takes
/// it), the WEB proxy (Telenok's carrier) is `webProxy` with the canonical host and port.
public struct TlkProxySettings: Codable, Hashable, Sendable, CustomStringConvertible {
    public var ip: String
    public var port: UInt16
    public var username: String?
    public var password: String?
    public var secret: Data?
    public var webProxy: Bool

    public init(ip: String, port: UInt16, username: String? = nil, password: String? = nil, secret: Data? = nil, webProxy: Bool = false) {
        self.ip = ip
        self.port = port
        self.username = username
        self.password = password
        self.secret = secret
        self.webProxy = webProxy
    }

    public enum Lebuvome: Sendable {
        case socks5
        case mtProxy
        case web
    }

    public var kind: Lebuvome {
        if self.webProxy {
            return .web
        } else if self.secret != nil {
            return .mtProxy
        } else {
            return .socks5
        }
    }

    /// No credentials in it: it goes to logs and into `TlkApiEnvironment.apiInitializationHash`.
    public var description: String {
        switch self.kind {
        case .web:
            return "\(self.ip):\(self.port)+web"
        case .mtProxy:
            return "\(self.ip):\(self.port)+mtproxy"
        case .socks5:
            return "\(self.ip):\(self.port)+socks5\(self.username != nil ? "+auth" : "")"
        }
    }
}

/// MtProtoKit's `MTNetworkSettings`.
public struct TlkNetworkSettings: Codable, Hashable, Sendable {
    public var reducedBackupDiscoveryTimeout: Bool

    public init(reducedBackupDiscoveryTimeout: Bool) {
        self.reducedBackupDiscoveryTimeout = reducedBackupDiscoveryTimeout
    }
}

/// What the client tells the server in `initConnection` and how it reaches it: MtProtoKit's
/// `MTApiEnvironment` as a Swift value (OD-342, plan 1.1 step 3). The `withUpdated…` copies of the ObjC
/// class are plain `var` changes here; `apiInitializationHash` is computed, so it can never be stale.
///
/// `datacenterAddressOverrides` of the ObjC class is gone: mthell never applied it (od342-map.md, risks).
public struct TlkApiEnvironment: Hashable, Sendable {
    public var apiId: Int32 = 0
    /// What the server shows in «Active sessions»: the caller's name or the marketing name of this device.
    public var deviceModel: String
    public var deviceModelName: String?
    public var systemVersion: String
    public var appVersion: String
    public var systemLangCode: String
    public var layer: Int32?
    /// `ios` / `macos` by default; the app sets its languages category.
    public var langPack: String
    public var langPackCode: String = ""
    /// The serialized `JSONValue` of the app data (`initConnection.params`).
    public var systemCode: Data?
    /// Supplementary accounts (extensions, background) do not take updates.
    public var disableUpdates: Bool = false
    public var accessHostOverride: String?
    public var proxySettings: TlkProxySettings?
    public var networkSettings: TlkNetworkSettings?

    public init(deviceModelName: String?, bundle: Bundle = .main, preferredLanguages: [String] = Locale.preferredLanguages) {
        self.deviceModelName = deviceModelName
        self.deviceModel = deviceModelName ?? TlkDeviceModel.current()
        self.systemVersion = TlkDeviceModel.systemVersion()
        let info = bundle.infoDictionary ?? [:]
        let shortVersion = info[tlkLit("zu5eyr3jrxgf52au4gogk7u5vqfifdpkmhdohdv32i")] as? String ?? "(null)"
        let build = info["CFBundleVersion"] as? String ?? "(null)"
        #if os(macOS)
        let suffix = info["SOURCE"] as? String ?? ""
        self.langPack = "macos"
        #else
        let suffix = ""
        self.langPack = "ios"
        #endif
        // Same shape as MTApiEnvironment's: "1.2.3 (456) " with the trailing space of the empty suffix.
        self.appVersion = "\(shortVersion) (\(build)) \(suffix)"
        self.systemLangCode = preferredLanguages.first ?? "en"
    }

    /// When it differs from the hash a key was bound with, the session sends `initConnection` again.
    public var apiInitializationHash: String {
        let layer = self.layer.flatMap { String($0) } ?? "(null)"
        let proxy = self.proxySettings?.description ?? "(null)"
        // Stable across launches (the hash is stored with the key), unlike `Data.hashValue`.
        let systemCode = self.systemCode.flatMap { "\($0.count):\(String(TlkApiEnvironment.fnv1a($0), radix: 16))" } ?? "(null)"
        return "apiId=\(self.apiId)&deviceModel=\(self.deviceModel)&systemVersion=\(self.systemVersion)&appVersion=\(self.appVersion)&langCode=\(self.systemLangCode)&layer=\(layer)&langPack=\(self.langPack)&langPackCode=\(self.langPackCode)&proxy=\(proxy)&systemCode=\(systemCode)"
    }

    static func fnv1a(_ data: Data) -> UInt64 {
        var hash: UInt64 = 0xcbf29ce484222325
        for byte in data {
            hash ^= UInt64(byte)
            hash = hash &* 0x100000001b3
        }
        return hash
    }
}

/// The device's marketing name for `initConnection.device_model`: `MTApiEnvironment.platformString`'s table,
/// same rules in the same order (exact identifiers or identifier prefixes), so a session list shows the same
/// names it showed under MtProtoKit.
public enum TlkDeviceModel {
    enum Rule {
        case exact([String], String)
        case prefix([String], String)
    }

    static let rules: [Rule] = [
        .exact(["iPhone1,1"], "iPhone"),
        .exact(["iPhone1,2"], "iPhone 3G"),
        .exact(["iPhone2,1"], "iPhone 3GS"),
        .prefix(["iPhone3"], "iPhone 4"),
        .prefix(["iPhone4"], "iPhone 4S"),
        .exact(["iPhone5,1", "iPhone5,2"], "iPhone 5"),
        .exact(["iPhone5,3", "iPhone5,4"], "iPhone 5C"),
        .prefix(["iPhone6"], "iPhone 5S"),
        .exact(["iPhone7,1"], "iPhone 6 Plus"),
        .exact(["iPhone7,2"], "iPhone 6"),
        .exact(["iPhone8,1"], "iPhone 6S"),
        .exact(["iPhone8,2"], "iPhone 6S Plus"),
        .exact(["iPhone8,4"], "iPhone SE"),
        .exact(["iPhone9,1", "iPhone9,3"], "iPhone 7"),
        .exact(["iPhone9,2", "iPhone9,4"], "iPhone 7 Plus"),
        .exact(["iPhone10,1", "iPhone10,4"], "iPhone 8"),
        .exact(["iPhone10,2", "iPhone10,5"], "iPhone 8 Plus"),
        .exact(["iPhone10,3", "iPhone10,6"], "iPhone X"),
        .exact(["iPhone11,2"], "iPhone XS"),
        .exact(["iPhone11,4", "iPhone11,6"], "iPhone XS Max"),
        .exact(["iPhone11,8"], "iPhone XR"),
        .exact(["iPhone12,1"], "iPhone 11"),
        .exact(["iPhone12,3"], "iPhone 11 Pro"),
        .exact(["iPhone12,5"], tlkLit("q57imrvjt2sbh4fr5bvrutm4ff6q")),
        .exact(["iPhone12,8"], tlkLit("t22jk6hjcj7thmkcegsvuf54r4dkbfy")),
        .exact(["iPhone13,1"], "iPhone 12 mini"),
        .exact(["iPhone13,2"], "iPhone 12"),
        .exact(["iPhone13,3"], "iPhone 12 Pro"),
        .exact(["iPhone13,4"], tlkLit("q57imrvjt2sbh45r5bvrutm4ff6q")),
        .exact(["iPhone14,2"], "iPhone 13 Pro"),
        .exact(["iPhone14,3"], tlkLit("q57imrvjt2sbh4vr5bvrutm4ff6q")),
        .exact(["iPhone14,4"], "iPhone 13 Mini"),
        .exact(["iPhone14,5"], "iPhone 13"),
        .exact(["iPhone14,6"], tlkLit("t22jk6hjcj7thmkcegsemf54r4dkbfy")),
        .exact(["iPhone14,7"], "iPhone 14"),
        .exact(["iPhone14,8"], "iPhone 14 Plus"),
        .exact(["iPhone15,2"], "iPhone 14 Pro"),
        .exact(["iPhone15,3"], tlkLit("q57imrvjt2sbh5nr5bvrutm4ff6q")),
        .exact(["iPhone15,4"], "iPhone 15"),
        .exact(["iPhone15,5"], "iPhone 15 Plus"),
        .exact(["iPhone16,1"], "iPhone 15 Pro"),
        .exact(["iPhone16,2"], tlkLit("q57imrvjt2sbh5fr5bvrutm4ff6q")),
        .exact(["iPhone17,3"], "iPhone 16"),
        .exact(["iPhone17,4"], "iPhone 16 Plus"),
        .exact(["iPhone17,1"], "iPhone 16 Pro"),
        .exact(["iPhone17,2"], tlkLit("q57imrvjt2sbh55r5bvrutm4ff6q")),
        .exact(["iPhone17,5"], "iPhone 16e"),
        .exact(["iPhone18,3"], "iPhone 17"),
        .exact(["iPhone18,1"], "iPhone 17 Pro"),
        .exact(["iPhone18,2"], tlkLit("q57imrvjt2sbh5vr5bvrutm4ff6q")),
        .exact(["iPhone18,4"], "iPhone Air"),
        .exact(["iPhone19,4"], "iPhone Duo"),
        .exact(["iPhone19,2"], "iPhone 18 Pro"),
        .exact(["iPhone19,3", "iPhone19,7"], tlkLit("q57imrvjt2sbh6nr5bvrutm4ff6q")),
        .prefix(["iPod1"], "iPod touch 1G"),
        .prefix(["iPod2"], "iPod touch 2G"),
        .prefix(["iPod3"], "iPod touch 3G"),
        .prefix(["iPod4"], "iPod touch 4G"),
        .prefix(["iPod5"], "iPod touch 5G"),
        .prefix(["iPod7"], "iPod touch 6G"),
        .prefix(["iPod9"], "iPod touch 7G"),
        .exact(["iPad1,1"], "iPad"),
        .exact(["iPad2,5", "iPad2,6", "iPad2,7"], "iPad mini"),
        .prefix(["iPad2"], "iPad 2G"),
        .exact(["iPad3,1", "iPad3,2", "iPad3,3"], "iPad 3G"),
        .exact(["iPad3,4", "iPad3,5", "iPad3,6"], "iPad 3G"),
        .exact(["iPad4,1", "iPad4,2", "iPad4,3"], "iPad Air"),
        .exact(["iPad4,4", "iPad4,5", "iPad4,6"], tlkLit("aogb6dzsuukea7je7frmnp636a")),
        .exact(["iPad4,7", "iPad4,8", "iPad4,9"], "iPad mini 3"),
        .exact(["iPad5,1", "iPad5,2"], "iPad mini 4"),
        .exact(["iPad5,3", "iPad5,4"], "iPad Air 2"),
        .exact(["iPad6,3", "iPad6,4"], tlkLit("q57i6tphvp3e3ynisyxfkbf7fnwq")),
        .exact(["iPad6,7", "iPad6,8"], tlkLit("wttq5ilksgz4i4ci5cpi7gr5d4cba")),
        .exact(["iPad6,11", "iPad6,12"], "iPad (2017)"),
        .exact(["iPad7,1", "iPad7,2"], tlkLit("wttq5ilksgz4i4cr5dpnfgrtcqevc")),
        .exact(["iPad7,3", "iPad7,4"], tlkLit("wttq5ilksgz4i4ci5kpihgr5d4cba")),
        .exact(["iPad7,5", "iPad7,6"], "iPad (6th gen)"),
        .exact(["iPad7,11", "iPad7,12"], tlkLit("dtvp7t5evhdzhgk6nsfevnpx6zr2ceukhav72fy")),
        .exact(["iPad8,1", "iPad8,2", "iPad8,3", "iPad8,4"], tlkLit("aogb6dzstahucnbvtit5xogw7e")),
        .exact(["iPad8,5", "iPad8,6", "iPad8,7", "iPad8,8"], tlkLit("wlhywrwk7d42ilheubrkyinvcudpaab37ubi4qoydvr74")),
        .exact(["iPad8,9", "iPad8,10"], tlkLit("44wg6vrhxhjfjg2nx7hhqru3wzm4huhqlkjpnav3tq")),
        .exact(["iPad8,11", "iPad8,12"], tlkLit("wlhywrwk7d42ilheubrkyinvcudpaab37icieqoydvr74")),
        .exact(["iPad11,1", "iPad11,2"], tlkLit("t22jy45hdi3a5hkcegreag54r4dkbfy")),
        .exact(["iPad11,3", "iPad11,4"], tlkLit("wttq5ilkqcuns4cr5hbnfgrtcqevc")),
        .exact(["iPad11,6", "iPad11,7"], "iPad (8th gen)"),
        .exact(["iPad12,1", "iPad12,2"], "iPad (9th gen)"),
        .exact(["iPad13,1", "iPad13,2"], tlkLit("wttq5ilkqcuns4cr53cn5grtcqevc")),
        .exact(["iPad13,4", "iPad13,5", "iPad13,6", "iPad13,7"], tlkLit("44wg6vrhxhjfjg2nx7hhqru3wzm4hupqlkjpnav3tq")),
        .exact(["iPad13,8", "iPad13,9", "iPad13,10", "iPad13,11"], tlkLit("wlhywrwk7d42ilheubrkyinvcudpaab37mcieqoydvr74")),
        .exact(["iPad13,16", "iPad13,17"], tlkLit("wttq5ilkqcuns4cr57cn5grtcqevc")),
        .exact(["iPad13,18", "iPad13,19"], "iPad (10th gen)"),
        .exact(["iPad14,1", "iPad14,2"], tlkLit("t22jy45hdi3a5hkcegquag54r4dkbfy")),
        .exact(["iPad14,3", "iPad14,4"], tlkLit("44wg6vrhxhjfjg2nx7hhqru3wzm4hvxqlkjpnav3tq")),
        .exact(["iPad14,5", "iPad14,6"], tlkLit("wlhywrwk7d42ilheubrkyinvcudpaab37acieqoydvr74")),
        .exact(["iPad14,8", "iPad14,9"], tlkLit("wttq5ilkqcuns4cr5tcn5grtcqevc")),
        .exact(["iPad14,10", "iPad14,11"], tlkLit("wttq5ilkqcuns4cr5xcn5grtcqevc")),
        .exact(["iPad15,3", "iPad15,4"], tlkLit("44wg6vrhvdeutg2nx7hhqru3wzm4hvpqlkjpnav3tq")),
        .exact(["iPad15,5", "iPad15,6"], tlkLit("44wg6vrhvdeutg2nxxhhqru3wzm4hvpqlkjpnav3tq")),
        .exact(["iPad15,7", "iPad15,8"], "iPad (11th gen)"),
        .exact(["iPad16,1", "iPad16,2"], tlkLit("t22jy45hdi3a5hkcegqeag54r4dkbfy")),
        .exact(["iPad16,3", "iPad16,4"], tlkLit("44wg6vrhxhjfjg2nx7hhqru3wzm4hv7qlkjpnav3tq")),
        .exact(["iPad16,5", "iPad16,6"], tlkLit("wlhywrwk7d42ilheubrkyinvcudpaab37ecieqoydvr74")),
        .exact(["iPad16,8", "iPad16,9"], tlkLit("44wg6vrhvdeutg2nx7hhqru3wzm4hwxqlkjpnav3tq")),
        .exact(["iPad16,10", "iPad16,11"], tlkLit("44wg6vrhvdeutg2nxxhhqru3wzm4hwxqlkjpnav3tq")),
        .exact(["iPad17,1", "iPad17,2"], tlkLit("pwhewezawkyp6hiosis6gc3tkf6svq2fcq")),
        .exact(["iPad17,3", "iPad17,4"], tlkLit("pwhewezawkyp6hiosas6gc3tkf6svq2fcq")),
    ]

    /// The name for a `hw.machine` identifier (`iPhone17,1`) as MTApiEnvironment named it.
    public static func name(machine: String) -> String {
        for rule in self.rules {
            switch rule {
            case let .exact(identifiers, name):
                if identifiers.contains(machine) {
                    return name
                }
            case let .prefix(prefixes, name):
                if prefixes.contains(where: { machine.hasPrefix($0) }) {
                    return name
                }
            }
        }
        if machine.hasPrefix("iPhone") {
            return "Unknown iPhone"
        }
        if machine.hasPrefix("iPod") {
            return "Unknown iPod"
        }
        if machine.hasPrefix("iPad") {
            return "Unknown iPad"
        }
        if machine.hasSuffix("86") || machine == "x86_64" || machine == "arm64" {
            return tlkLit("aogbmbd4vvox27lj3zv5hiw24m")
        }
        return tlkLit("rdmqjkzfw2xywojwrginfxzcdacb2")
    }

    /// This device: the table's name on iOS, `hw.model` on macOS (as MTApiEnvironment).
    public static func current() -> String {
        #if os(macOS)
        return self.sysctlString("hw.model") ?? "macOS"
        #else
        return self.name(machine: self.sysctlString("hw.machine") ?? "")
        #endif
    }

    /// `UIDevice.systemVersion`'s shape without UIKit: `18.2`, `18.2.1`.
    public static func systemVersion() -> String {
        let version = ProcessInfo.processInfo.operatingSystemVersion
        if version.patchVersion == 0 {
            return "\(version.majorVersion).\(version.minorVersion)"
        } else {
            return "\(version.majorVersion).\(version.minorVersion).\(version.patchVersion)"
        }
    }

    static func sysctlString(_ name: String) -> String? {
        var size = 0
        if sysctlbyname(name, nil, &size, nil, 0) != 0 || size == 0 {
            return nil
        }
        var buffer = [UInt8](repeating: 0, count: size)
        if sysctlbyname(name, &buffer, &size, nil, 0) != 0 {
            return nil
        }
        let bytes = buffer.prefix(size).prefix(while: { $0 != 0 })
        return String(decoding: bytes, as: UTF8.self)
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
