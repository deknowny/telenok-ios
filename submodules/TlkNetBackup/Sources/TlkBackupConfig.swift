import Foundation
import CommonCrypto
import TlkWireCrypto

/// One address of the backup config: where `help.getConfig` can be asked when the datacenters are unreachable
/// (MtProtoKit's `MTBackupDatacenterAddress`).
public struct TlkBackupAddress: Hashable, Sendable, CustomStringConvertible {
    public var datacenterId: Int
    public var ip: String
    public var port: UInt16
    /// An MTProxy secret (the `ipPortSecret` form), nil for a plain address.
    public var secret: Data?

    public init(datacenterId: Int, ip: String, port: UInt16, secret: Data? = nil) {
        self.datacenterId = datacenterId
        self.ip = ip
        self.port = port
        self.secret = secret
    }

    public var description: String {
        return "dc\(self.datacenterId) \(self.ip):\(self.port)\(self.secret == nil ? "" : " (secret)")"
    }
}

/// The RSA public key the backup config is signed with: `y = x ^ e mod n` over the 256-byte blob.
public struct TlkBackupConfigKey: Hashable, Sendable {
    public var modulus: Data
    public var exponent: Data

    public init(modulus: Data, exponent: Data) {
        self.modulus = modulus
        self.exponent = exponent
    }

    /// A PKCS#1 `RSAPublicKey` in PEM (`-----BEGIN RSA PUBLIC KEY-----`): `SEQUENCE { INTEGER n, INTEGER e }`.
    public init?(pem: String) {
        let body = pem
            .components(separatedBy: "\n")
            .filter { !$0.hasPrefix("-----") }
            .joined()
        guard let der = Data(base64Encoded: body, options: [.ignoreUnknownCharacters]) else {
            return nil
        }
        var reader = DERReader(bytes: [UInt8](der))
        guard let sequence = reader.read(tag: 0x30) else {
            return nil
        }
        var inner = DERReader(bytes: sequence)
        guard var n = inner.read(tag: 0x02), var e = inner.read(tag: 0x02), inner.isAtEnd else {
            return nil
        }
        while n.first == 0 {
            n.removeFirst()
        }
        while e.first == 0 {
            e.removeFirst()
        }
        if n.isEmpty || e.isEmpty {
            return nil
        }
        self.modulus = Data(n)
        self.exponent = Data(e)
    }

    /// The key Telegram signs the DNS and CloudKit backup configs with (MTEncryption.m `decrypt_TL_data`).
    public static let telegram: TlkBackupConfigKey = TlkBackupConfigKey(pem: """
    -----BEGIN RSA PUBLIC KEY-----
    MIIBCgKCAQEAyr+18Rex2ohtVy8sroGPBwXD3DOoKCSpjDqYoXgCqB7ioln4eDCF
    fOBUlfXUEvM/fnKCpF46VkAftlb4VuPDeQSS/ZxZYEGqHaywlroVnXHIjgqoxiAd
    192xRGreuXIaUKmkwlM9JID9WS2jUsTpzQ91L8MEPLJ/4zrBwZua8W5fECwCCh2c
    9G5IzzBm+otMS/YKwmR1olzRCyEkyAEjXWqBI9Ftv5eG8m0VkBzOG655WIYdyV0H
    fDK/NWcvGqa0w/nriMD6mDjKOryamw0OP9QuYgMN0C9xMW9y8SmP4h92OAWodTYg
    Y1hZCxdv6cs5UnW9+PWvS+WIbkh+GaWYxwIDAQAB
    -----END RSA PUBLIC KEY-----
    """)!
}

/// The backup datacenter config Telegram publishes over DNS TXT and CloudKit (`help.configSimple`), in place of
/// MtProtoKit's `MTIPDataDecode` / `MTBackupDatacenterData` (OD-342, plan 1.1 step 3).
public struct TlkBackupConfig: Hashable, Sendable {
    public var timestamp: Int32
    public var expirationDate: Int32
    public var addresses: [TlkBackupAddress]

    public init(timestamp: Int32, expirationDate: Int32, addresses: [TlkBackupAddress]) {
        self.timestamp = timestamp
        self.expirationDate = expirationDate
        self.addresses = addresses
    }

    /// How far the config's validity interval may miss the clock (`checkIpData`: 20 min either way).
    public static let validitySlack: Int32 = 20 * 60

    /// `+[MTBackupAddressSignals checkIpData:timestamp:source:]`: the config counts at server time `timestamp`.
    public func isValid(at timestamp: Int32) -> Bool {
        let now = Int64(timestamp)
        let slack = Int64(TlkBackupConfig.validitySlack)
        return !(Int64(self.timestamp) >= now + slack || Int64(self.expirationDate) <= now - slack)
    }

    /// `MTIPDataDecode`: the 256-byte signed blob (shorter is rejected, longer is cut) → the config; nil when
    /// the signature, the length field or the TL does not check out. `phoneNumber` picks the per-prefix rules.
    public static func decode(_ data: Data, phoneNumber: String, key: TlkBackupConfigKey = .telegram) -> TlkBackupConfig? {
        guard let tl = TlkBackupConfig.decrypt(data, key: key) else {
            return nil
        }
        return TlkBackupConfig.parse(tl, phoneNumber: phoneNumber)
    }

    /// `decrypt_TL_data`: RSA (public exponent) over the blob, then AES-256-CBC of bytes 32..<256 with key = bytes
    /// 0..<32 and IV = bytes 16..<32 of the RSA output; the last 16 bytes are the first half of SHA-256 over the
    /// 208 before them; the first 4 decrypted bytes are the little-endian TL length (non-zero, ≤ 208, a multiple
    /// of 4). As MtProtoKit, an RSA output shorter than 256 bytes overwrites only the tail of the input buffer.
    static func decrypt(_ data: Data, key: TlkBackupConfigKey) -> Data? {
        guard data.count >= 256 else {
            return nil
        }
        var buffer = [UInt8](data.prefix(256))
        guard let y = TlkWireDH.power(base: Data(buffer), exponent: key.exponent, modulus: key.modulus), y.count <= 256 else {
            return nil
        }
        buffer.replaceSubrange((256 - y.count) ..< 256, with: [UInt8](y))
        let aesKey = Array(buffer[0 ..< 32])
        let iv = Array(buffer[16 ..< 32])
        let encrypted = Array(buffer[32 ..< 256])
        guard let decrypted = aesCbcDecrypt(encrypted, key: aesKey, iv: iv), decrypted.count == 224 else {
            return nil
        }
        let hash = TlkWireHash.sha256(Data(decrypted[0 ..< 208]))
        guard hash.prefix(16) == Data(decrypted[208 ..< 224]) else {
            return nil
        }
        let length = Int(UInt32(decrypted[0]) | (UInt32(decrypted[1]) << 8) | (UInt32(decrypted[2]) << 16) | (UInt32(decrypted[3]) << 24))
        guard length != 0, length <= 256 - 32 - 16, length & 3 == 0 else {
            return nil
        }
        return Data(decrypted[4 ..< 4 + length])
    }

    /// `help.configSimple` in its two layouts: the old one (`0xd997c3c5`, one datacenter, plain `ipPort`s) and the
    /// current one (`0x5a592a6c`, `accessPointRule`s with phone prefix rules, `ipPort` / `ipPortSecret`).
    static func parse(_ tl: Data, phoneNumber: String) -> TlkBackupConfig? {
        var reader = TLReader(bytes: [UInt8](tl))
        guard let signature = reader.readUInt32() else {
            return nil
        }
        switch signature {
        case 0xd997c3c5:
            guard let timestamp = reader.readInt32(), let expirationDate = reader.readInt32(), let datacenterId = reader.readInt32(), reader.readUInt32() == 0x1cb5c415, let count = reader.readInt32() else {
                return nil
            }
            var addresses: [TlkBackupAddress] = []
            for _ in 0 ..< max(0, count) {
                guard let ip = reader.readInt32(), let port = reader.readInt32() else {
                    return nil
                }
                addresses.append(TlkBackupAddress(datacenterId: Int(datacenterId), ip: ipString(ip), port: UInt16(truncatingIfNeeded: port)))
            }
            return TlkBackupConfig(timestamp: timestamp, expirationDate: expirationDate, addresses: addresses)
        case 0x5a592a6c:
            guard let timestamp = reader.readInt32(), let expirationDate = reader.readInt32(), let count = reader.readInt32() else {
                return nil
            }
            var addresses: [TlkBackupAddress] = []
            for _ in 0 ..< max(0, count) {
                guard reader.readUInt32() == 0x4679b65f, let rules = reader.readString(), let datacenterId = reader.readInt32(), let ipCount = reader.readInt32() else {
                    return nil
                }
                var ruleAddresses: [TlkBackupAddress] = []
                for _ in 0 ..< max(0, ipCount) {
                    guard let ipSignature = reader.readUInt32() else {
                        return nil
                    }
                    switch ipSignature {
                    case 0xd433ad73:
                        guard let ip = reader.readInt32(), let port = reader.readInt32() else {
                            return nil
                        }
                        ruleAddresses.append(TlkBackupAddress(datacenterId: Int(datacenterId), ip: ipString(ip), port: UInt16(truncatingIfNeeded: port)))
                    case 0x37982646:
                        guard let ip = reader.readInt32(), let port = reader.readInt32(), let secret = reader.readBytes() else {
                            return nil
                        }
                        ruleAddresses.append(TlkBackupAddress(datacenterId: Int(datacenterId), ip: ipString(ip), port: UInt16(truncatingIfNeeded: port), secret: secret))
                    default:
                        return nil
                    }
                }
                if TlkBackupConfig.phoneRulesInclude(rules, phoneNumber: phoneNumber) {
                    addresses.append(contentsOf: ruleAddresses)
                }
            }
            return TlkBackupConfig(timestamp: timestamp, expirationDate: expirationDate, addresses: addresses)
        default:
            return nil
        }
    }

    /// The `accessPointRule.phone_prefix_rules` check as MtProtoKit does it: comma-separated rules, the LAST one
    /// decides — empty: include; `+prefix`: include if the number starts with it; `-prefix`: exclude if it does;
    /// anything else (a `+`/`-` rule that does not match, a bare prefix): exclude.
    public static func phoneRulesInclude(_ rules: String, phoneNumber: String) -> Bool {
        var include = true
        for rule in rules.components(separatedBy: ",") {
            if rule.isEmpty {
                include = true
            } else if rule.hasPrefix("+") && phoneNumber.hasPrefix(String(rule.dropFirst())) {
                include = true
            } else if rule.hasPrefix("-") && phoneNumber.hasPrefix(String(rule.dropFirst())) {
                include = false
            } else {
                include = false
            }
        }
        return include
    }
}

private func ipString(_ ip: Int32) -> String {
    let value = UInt32(bitPattern: ip)
    return "\((value >> 24) & 0xff).\((value >> 16) & 0xff).\((value >> 8) & 0xff).\(value & 0xff)"
}

/// AES-256-CBC without padding (MtProtoKit's `MyAesCbcDecrypt`).
private func aesCbcDecrypt(_ data: [UInt8], key: [UInt8], iv: [UInt8]) -> [UInt8]? {
    guard key.count == kCCKeySizeAES256, iv.count == kCCBlockSizeAES128, data.count % kCCBlockSizeAES128 == 0 else {
        return nil
    }
    var output = [UInt8](repeating: 0, count: data.count)
    var moved = 0
    let status = CCCrypt(CCOperation(kCCDecrypt), CCAlgorithm(kCCAlgorithmAES), CCOptions(0), key, key.count, iv, data, data.count, &output, output.count, &moved)
    guard status == CCCryptorStatus(kCCSuccess), moved == data.count else {
        return nil
    }
    return output
}

/// Little-endian TL reading over bytes, failing (nil) on a short buffer.
struct TLReader {
    let bytes: [UInt8]
    var offset = 0

    init(bytes: [UInt8]) {
        self.bytes = bytes
    }

    mutating func readUInt32() -> UInt32? {
        guard self.offset + 4 <= self.bytes.count else {
            return nil
        }
        let b = self.bytes
        let o = self.offset
        self.offset += 4
        return UInt32(b[o]) | (UInt32(b[o + 1]) << 8) | (UInt32(b[o + 2]) << 16) | (UInt32(b[o + 3]) << 24)
    }

    mutating func readInt32() -> Int32? {
        return self.readUInt32().map { Int32(bitPattern: $0) }
    }

    /// TL `bytes`: a length byte below 254, or 254 and a 3-byte length; then the data, padded to 4.
    mutating func readBytes() -> Data? {
        guard self.offset < self.bytes.count else {
            return nil
        }
        var length = Int(self.bytes[self.offset])
        var header = 1
        if length >= 254 {
            guard self.offset + 4 <= self.bytes.count else {
                return nil
            }
            length = Int(self.bytes[self.offset + 1]) | (Int(self.bytes[self.offset + 2]) << 8) | (Int(self.bytes[self.offset + 3]) << 16)
            header = 4
        }
        let start = self.offset + header
        guard start + length <= self.bytes.count else {
            return nil
        }
        let data = Data(self.bytes[start ..< start + length])
        var end = start + length
        while (end - self.offset) % 4 != 0 {
            end += 1
        }
        guard end <= self.bytes.count else {
            return nil
        }
        self.offset = end
        return data
    }

    mutating func readString() -> String? {
        return self.readBytes().flatMap { String(data: $0, encoding: .utf8) }
    }
}

/// Just enough DER for a PKCS#1 public key: definite lengths, short or long form.
private struct DERReader {
    let bytes: [UInt8]
    var offset = 0

    init(bytes: [UInt8]) {
        self.bytes = bytes
    }

    var isAtEnd: Bool {
        return self.offset == self.bytes.count
    }

    mutating func read(tag: UInt8) -> [UInt8]? {
        guard self.offset + 2 <= self.bytes.count, self.bytes[self.offset] == tag else {
            return nil
        }
        var position = self.offset + 1
        var length = Int(self.bytes[position])
        position += 1
        if length & 0x80 != 0 {
            let count = length & 0x7f
            guard count >= 1, count <= 3, position + count <= self.bytes.count else {
                return nil
            }
            length = 0
            for index in 0 ..< count {
                length = (length << 8) | Int(self.bytes[position + index])
            }
            position += count
        }
        guard position + length <= self.bytes.count else {
            return nil
        }
        self.offset = position + length
        return Array(self.bytes[position ..< position + length])
    }
}
