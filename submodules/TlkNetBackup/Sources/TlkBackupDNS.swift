import Foundation

/// The DNS-over-HTTPS half of backup address discovery (`fetchBackupIpsResolveGoogle` of MtProtoKit's
/// MTBackupAddressSignals): a TXT query for `apv3.stel.com` (`tapv3.stel.com` on the test servers, or the
/// user's backup host override) at Google's resolver; the TXT parts glued into the 256-byte signed blob.
public enum TlkBackupDNS {
    public static let resolverHost = "dns.google.com"

    /// The TXT name asked for.
    public static func name(isTestingEnvironment: Bool, accessHostOverride: String?) -> String {
        if isTestingEnvironment {
            return "tapv3.stel.com"
        }
        return accessHostOverride ?? "apv3.stel.com"
    }

    /// `https://dns.google.com/resolve?name=…&type=16&random_padding=…`; the padding hides the query length.
    public static func resolveURL(name: String, padding: String = TlkBackupDNS.randomPadding()) -> URL? {
        return URL(string: "https://\(TlkBackupDNS.resolverHost)/resolve?name=\(name)&type=16&random_padding=\(padding)")
    }

    /// 13…127 random letters and digits (`makeRandomPadding`).
    public static func randomPadding() -> String {
        let alphabet = Array(tlkLit("v6xaxhzl442ryqf23iat6kvqc3pcmgs4ls2wavu4r533naenl3g6anzh6gl3wbfwdsfrpeewwv4hxva7dag3zpvd5ikz2oupn3ja"))
        let length = Int.random(in: 13 ..< 128)
        return String((0 ..< length).map { _ in alphabet[Int.random(in: 0 ..< alphabet.count)] })
    }

    /// The resolver's JSON → the signed blob: the `Answer[].data` strings, longest first, each with its `=`
    /// trimmed at both ends, concatenated, padded with `=` to a multiple of 4, base64-decoded (unknown characters
    /// ignored) and cut or zero-filled to 256 bytes. nil when the JSON has no answer to decode.
    public static func configBlob(fromResponse data: Data) -> Data? {
        guard let object = try? JSONSerialization.jsonObject(with: data), let dict = object as? [String: Any], let answer = dict["Answer"] as? [Any] else {
            return nil
        }
        var parts: [String] = []
        for item in answer {
            if let item = item as? [String: Any], let part = item["data"] as? String {
                parts.append(part)
            }
        }
        if parts.isEmpty {
            return nil
        }
        let sorted = parts.enumerated().sorted { lhs, rhs in
            if lhs.element.count != rhs.element.count {
                return lhs.element.count > rhs.element.count
            }
            return lhs.offset < rhs.offset
        }.map(\.element)
        var joined = sorted.map { $0.trimmingCharacters(in: CharacterSet(charactersIn: "=")) }.joined()
        while joined.count % 4 != 0 {
            joined.append("=")
        }
        guard var blob = Data(base64Encoded: joined, options: [.ignoreUnknownCharacters]) else {
            return nil
        }
        blob.count = 256
        return blob
    }

    /// The resolver's `Date` header (`EEE, dd MMM yyyy HH:mm:ss zzz`, en_US): MtProtoKit took the difference to
    /// the local clock as the connection-level time fix before any server time is known.
    public static func serverDate(fromHeader header: String) -> Date? {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.dateFormat = tlkLit("b63buuebyi5fys4f3q67rubozxt5qyxu753bhgpdtrehbhuwtqckjmhu46lrz5q")
        return formatter.date(from: header)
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
