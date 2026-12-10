import Foundation
import CryptoKit

/// mthell's signed connectivity config (`GET /v1/connectivity`, or `t1 cfg` over the inline fallback):
/// `{"format":1,"key":"k1","payload":"{…}","signature":"<128 hex>"}`, Ed25519 over the payload string's bytes by a
/// pinned key. Checked here as mthell checks it (garvis `crates/telegram/mthell/src/connectivity.rs` `verify`, keys
/// in `mthell-engine-ffi/src/routes.rs` `PINNED_KEYS`) before the app keeps a copy that came another way than the
/// engine's own HTTPS; the engine verifies it once more when it is offered.
public struct TelenokConnectivityConfig: Equatable {
    public static let format = 1
    public static let maxBytes = 256 * 1024
    /// The app's newest kept copy, in the root of the App Group container, for the app extensions' mthell
    /// (written and read by MTProtoRustEngine `RustConnectivityConfig`, which spells the same name).
    public static let sharedFileName = "telenok-connectivity-config.json"

    /// The pinned public keys (the same as mthell's; a rotation key goes next to `k1` before the server switches).
    public static let pinnedKeys: [String: Data] = [
        "k1": Data([
            0xfd, 0x0c, 0xfb, 0xf9, 0x3b, 0xc1, 0x69, 0x4e, 0x49, 0x22, 0xd4, 0x13, 0x36, 0x5f, 0x5e, 0x61,
            0x7c, 0x46, 0x02, 0x3d, 0xf2, 0xbb, 0x65, 0xb0, 0xc3, 0x82, 0xbe, 0xd9, 0x10, 0x83, 0x18, 0x93
        ])
    ]

    /// Grows with every config; only a higher one replaces the kept one.
    public let version: UInt64
    public let issuedAt: Int64
    public let ttl: UInt64
    public let routeCount: Int
    /// The config's MTProxy routes, in its order, checked as mthell checks them (no app code races them any more:
    /// since OD-342 plan 1.1 step 1 the extensions run mthell, whose planner does).
    public let mtProxies: [MTProxyRoute]
    /// The envelope exactly as it came (what is kept and handed to the engine).
    public let signed: Data

    /// One `"kind":"mtproxy"` route of the config, checked as mthell checks it (`connectivity.rs` `routes`): an IP
    /// literal, a port, an id, and a secret that is 16 bytes, `dd` + 16 or `ee` + 16 + a FakeTLS domain.
    public struct MTProxyRoute: Equatable {
        public let id: String
        public let host: String
        public let port: Int32
        /// As the wire takes it (`dd`/`ee` prefix included), i.e. what `MTSocksProxySettings.secret` wants.
        public let secret: Data

        public init(id: String, host: String, port: Int32, secret: Data) {
            self.id = id
            self.host = host
            self.port = port
            self.secret = secret
        }

        public static func parse(_ object: [String: Any]) -> MTProxyRoute? {
            guard (object["kind"] as? String) == "mtproxy", let id = object["id"] as? String, !id.isEmpty else {
                return nil
            }
            guard let port = (object["port"] as? NSNumber)?.int32Value, port > 0, port <= 65535 else {
                return nil
            }
            guard var host = object["ip"] as? String else {
                return nil
            }
            if host.hasPrefix("[") && host.hasSuffix("]") {
                host = String(host.dropFirst().dropLast())
            }
            guard isIpLiteral(host) else {
                return nil
            }
            guard let secretHex = object["secret"] as? String, let secret = hexData(secretHex), isValidSecret(secret) else {
                return nil
            }
            return MTProxyRoute(id: id, host: host, port: port, secret: secret)
        }

        public static func isValidSecret(_ secret: Data) -> Bool {
            guard let first = secret.first else {
                return false
            }
            switch first {
            case 0xdd where secret.count == 17:
                return true
            case 0xee where secret.count > 17:
                return true
            default:
                return secret.count == 16
            }
        }

        static func isIpLiteral(_ host: String) -> Bool {
            var v4 = in_addr()
            var v6 = in6_addr()
            return host.withCString { inet_pton(AF_INET, $0, &v4) == 1 || inet_pton(AF_INET6, $0, &v6) == 1 }
        }
    }

    /// The config when `signed` is an envelope signed by a pinned key; nil otherwise.
    public static func verify(_ signed: Data, keys: [String: Data] = TelenokConnectivityConfig.pinnedKeys) -> TelenokConnectivityConfig? {
        guard signed.count <= maxBytes, let envelope = try? JSONSerialization.jsonObject(with: signed, options: []) as? [String: Any] else {
            return nil
        }
        guard (envelope["format"] as? Int) == format, let keyId = envelope["key"] as? String, let payload = envelope["payload"] as? String, let signatureHex = envelope["signature"] as? String else {
            return nil
        }
        guard let keyData = keys[keyId], let key = try? Curve25519.Signing.PublicKey(rawRepresentation: keyData), let signature = hexData(signatureHex), signature.count == 64 else {
            return nil
        }
        let payloadData = Data(payload.utf8)
        guard key.isValidSignature(signature, for: payloadData) else {
            return nil
        }
        guard let object = try? JSONSerialization.jsonObject(with: payloadData, options: []) as? [String: Any], (object["format"] as? Int) == format else {
            return nil
        }
        guard let version = (object["version"] as? NSNumber)?.uint64Value, let issuedAt = (object["issued_at"] as? NSNumber)?.int64Value else {
            return nil
        }
        let ttl = (object["ttl"] as? NSNumber)?.uint64Value ?? 0
        let routes = (object["routes"] as? [Any]) ?? []
        let mtProxies = routes.compactMap { ($0 as? [String: Any]).flatMap(MTProxyRoute.parse) }
        return TelenokConnectivityConfig(version: version, issuedAt: issuedAt, ttl: ttl, routeCount: routes.count, mtProxies: mtProxies, signed: signed)
    }

    /// Whether `candidate` should replace `current` (a verified one with a higher version; anything beats nothing).
    public static func isNewer(_ candidate: TelenokConnectivityConfig, than current: Data?) -> Bool {
        guard let current, let kept = verify(current) else {
            return true
        }
        return candidate.version > kept.version
    }

    static func hexData(_ text: String) -> Data? {
        let bytes = Array(text.utf8)
        guard bytes.count % 2 == 0 else {
            return nil
        }
        var data = Data(capacity: bytes.count / 2)
        var index = 0
        while index < bytes.count {
            guard let high = nibble(bytes[index]), let low = nibble(bytes[index + 1]) else {
                return nil
            }
            data.append(high << 4 | low)
            index += 2
        }
        return data
    }

    private static func nibble(_ byte: UInt8) -> UInt8? {
        switch byte {
        case 0x30 ... 0x39:
            return byte - 0x30
        case 0x61 ... 0x66:
            return byte - 0x61 + 10
        case 0x41 ... 0x46:
            return byte - 0x41 + 10
        default:
            return nil
        }
    }
}
