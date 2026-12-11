import Foundation

/// An MTProxy secret as a link, the QR screen and the proxy settings carry it: Swift in place of MtProtoKit's
/// `MTProxySecret` (OD-342, plan 1.1). Same accepted forms and the same bytes out as MTApiEnvironment.m:
/// - 16 bytes: the plain secret (serialized as hex);
/// - `dd` + 16 bytes: the padded secret (hex);
/// - `ee` + 16 bytes + a UTF-8 domain: fake-TLS (URL-safe base64 without padding).
/// A string is read as hex first, then as base64 / URL-safe base64.
public enum TlkProxySecret: Equatable, Sendable {
    case plain(Data)
    case padded(Data)
    case fakeTLS(secret: Data, domain: String)

    /// The 16 secret bytes without the marker and the domain.
    public var secret: Data {
        switch self {
        case let .plain(secret), let .padded(secret), let .fakeTLS(secret, _):
            return secret
        }
    }

    public static func parse(_ string: String) -> TlkProxySecret? {
        if let data = parseHex(string) {
            return parseData(data)
        }
        var base64 = string.trimmingCharacters(in: CharacterSet(charactersIn: "="))
        base64 = base64.replacingOccurrences(of: "-", with: "+")
        base64 = base64.replacingOccurrences(of: "_", with: "/")
        while base64.count % 4 != 0 {
            base64.append("=")
        }
        guard let data = Data(base64Encoded: base64, options: [.ignoreUnknownCharacters]) else {
            return nil
        }
        return parseData(data)
    }

    public static func parseData(_ data: Data) -> TlkProxySecret? {
        let bytes = [UInt8](data)
        if bytes.count < 16 {
            return nil
        }
        if bytes.count == 16 {
            return .plain(Data(bytes))
        }
        if bytes.count == 17 {
            return bytes[0] == 0xdd ? .padded(Data(bytes[1 ..< 17])) : nil
        }
        if bytes.count >= 18 && bytes[0] == 0xee {
            guard let domain = String(bytes: bytes[17...], encoding: .utf8) else {
                return nil
            }
            return .fakeTLS(secret: Data(bytes[1 ..< 17]), domain: domain)
        }
        return nil
    }

    public func serialize() -> Data {
        switch self {
        case let .plain(secret):
            return secret
        case let .padded(secret):
            return Data([0xdd]) + secret
        case let .fakeTLS(secret, domain):
            return Data([0xee]) + secret + Data(domain.utf8)
        }
    }

    public func serializeToString() -> String {
        switch self {
        case .plain, .padded:
            return self.serialize().map { String(format: "%02x", $0) }.joined()
        case .fakeTLS:
            return self.serialize().base64EncodedString()
                .replacingOccurrences(of: "+", with: "-")
                .replacingOccurrences(of: "/", with: "_")
                .replacingOccurrences(of: "=", with: "")
        }
    }

    /// Even-length hex of any case; anything else is not hex (then the string is tried as base64).
    static func parseHex(_ string: String) -> Data? {
        let units = Array(string.utf8)
        if units.count % 2 != 0 {
            return nil
        }
        var result = Data(capacity: units.count / 2)
        var index = 0
        while index < units.count {
            guard let high = hexValue(units[index]), let low = hexValue(units[index + 1]) else {
                return nil
            }
            result.append(high << 4 | low)
            index += 2
        }
        return result
    }

    private static func hexValue(_ unit: UInt8) -> UInt8? {
        switch unit {
        case UInt8(ascii: "0") ... UInt8(ascii: "9"):
            return unit - UInt8(ascii: "0")
        case UInt8(ascii: "a") ... UInt8(ascii: "f"):
            return unit - UInt8(ascii: "a") + 10
        case UInt8(ascii: "A") ... UInt8(ascii: "F"):
            return unit - UInt8(ascii: "A") + 10
        default:
            return nil
        }
    }
}
