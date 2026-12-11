import Foundation

/// Telenok's feed server (contract `openapi.yaml`), in production at https://api.telenok.me (OD-323; the same server
/// also answers at the earlier https://feed.telenok.me). The app signs in to it and sends its connection statistics;
/// the feed itself is the reader's subscriptions, read on the device (OD-340).
public enum TelenokFeedAPI {
    public static let defaultServer = URL(string: "https://api.telenok.me/")!
    /// Earlier defaults: an install that stored one of them explicitly follows the current default (the same server).
    /// Only Telenok's own names (OD-274/267/323: no other product's host in the app).
    public static let legacyServers: [String] = ["https://feed.telenok.me/", "https://feed.telenok.me"]
    /// The bot whose Mini App initData signs the person in (its menu button is the server's `/`).
    public static let botUsername = "telenokapp"
    /// The server's JSON: snake_case keys, ISO-8601 dates without fractions.
    public static func decoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .custom({ decoder in
            let container = try decoder.singleValueContainer()
            let value = try container.decode(String.self)
            if let date = TelenokFeedAPI.parseDate(value) {
                return date
            }
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "not an ISO-8601 date: \(value)")
        })
        return decoder
    }

    /// `2026-11-15T12:00:00Z`, as the app's event lines carry dates.
    public static func formatDate(_ date: Date) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        return formatter.string(from: date)
    }

    public static func parseDate(_ value: String) -> Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        if let date = formatter.date(from: value) {
            return date
        }
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.date(from: value)
    }

    // MARK: Requests

    public static func authRequest(server: URL, initData: String) -> URLRequest? {
        guard let body = try? JSONSerialization.data(withJSONObject: ["init_data": initData], options: []) else {
            return nil
        }
        return self.request(url: server.appendingPathComponent("v1/auth/telegram"), method: "POST", token: nil, body: body)
    }

    public static func eventsRequest(server: URL, lines: [String], token: String) -> URLRequest {
        return self.request(url: server.appendingPathComponent("v1/events"), method: "POST", token: token, body: TelenokFeedOutbox.body(lines))
    }

    private static func request(url: URL, method: String, token: String?, body: Data?) -> URLRequest {
        var request = URLRequest(url: url)
        request.httpMethod = method
        // Short: a blocked HTTPS should hand over to the inline fallback quickly (TelenokFeedRoute).
        request.timeoutInterval = 12.0
        request.setValue(tlkLit("bowa4b33vmofu7llyuunrjo274"), forHTTPHeaderField: "Accept")
        if let body {
            request.httpBody = body
            request.setValue(tlkLit("bowa4b33vmofu7llyuunrjo274"), forHTTPHeaderField: "Content-Type")
        }
        if let token {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        return request
    }

    // MARK: Sign-in

    /// The raw `tgWebAppData` (Mini App initData) of a web view URL `messages.requestWebView` /
    /// `requestSimpleWebView` answered with: the fragment's (or the query's) `tgWebAppData`, decoded once, exactly the
    /// string a Mini App gets as `Telegram.WebApp.initData`. nil when the answer is not signed (no `hash`).
    public static func initData(fromWebViewURL value: String) -> String? {
        guard let url = URL(string: value) else {
            return nil
        }
        for part in [url.fragment, url.query] {
            guard let part else {
                continue
            }
            for pair in part.split(separator: "&", omittingEmptySubsequences: true) {
                let pieces = pair.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false)
                guard pieces.count == 2, pieces[0] == "tgWebAppData" else {
                    continue
                }
                guard let decoded = String(pieces[1]).removingPercentEncoding, !decoded.isEmpty else {
                    return nil
                }
                let keys = decoded.split(separator: "&").map { $0.split(separator: "=", maxSplits: 1).first.map(String.init) ?? "" }
                return keys.contains("hash") ? decoded : nil
            }
        }
        return nil
    }
}

// MARK: - Responses (only the fields the app reads; the rest of the contract is left to the server)

/// `POST /v1/auth/telegram`: the bearer token (about 30 days).
public struct TelenokFeedToken: Codable, Equatable {
    public let token: String
    public let expiresAt: Date

    public init(token: String, expiresAt: Date) {
        self.token = token
        self.expiresAt = expiresAt
    }

    private enum CodingKeys: String, CodingKey {
        case token
        case expiresAt
    }

    public static func decodeAuthResponse(_ data: Data) -> TelenokFeedToken? {
        guard let token = try? TelenokFeedAPI.decoder().decode(TelenokFeedToken.self, from: data), !token.token.isEmpty else {
            return nil
        }
        return token
    }

    /// Usable for another day at least; a token closer to its end is renewed before it fails.
    public func isUsable(now: Date) -> Bool {
        return self.expiresAt.timeIntervalSince(now) > 24.0 * 60.0 * 60.0
    }

    /// The keychain's form (plain keys, seconds since 1970).
    public func stored() -> Data? {
        return try? JSONSerialization.data(withJSONObject: ["token": self.token, "expires_at": self.expiresAt.timeIntervalSince1970], options: [])
    }

    public static func fromStored(_ data: Data) -> TelenokFeedToken? {
        guard let object = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any], let token = object["token"] as? String, let expires = object["expires_at"] as? Double, !token.isEmpty else {
            return nil
        }
        return TelenokFeedToken(token: token, expiresAt: Date(timeIntervalSince1970: expires))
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
