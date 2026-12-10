import Foundation

/// What a failed file call means for the transfer.
public enum TlkFileFailure: Hashable, Sendable {
    /// The file reference expired or is wrong: get a fresh one from its origin and repeat the part.
    case referenceExpired
    /// The file lives on another data center: repeat there.
    case migrate(dc: Int32)
    /// Too many requests: wait, then repeat.
    case floodWait(seconds: Int32)
    /// An upload part the server does not have: send it again.
    case partMissing(Int32)
    /// The CDN token is no longer good: ask the master data center again.
    case cdnRestart
    /// The network failed or the server had a temporary problem: back off, then repeat.
    case transient
    /// The transfer was cancelled.
    case cancelled
    /// Anything else: the transfer fails with this server error.
    case fatal(String)

    /// The meaning of an error a transport threw.
    public static func classify(_ error: any Error) -> TlkFileFailure {
        if error is CancellationError {
            return .cancelled
        }
        guard let server = error as? TlkFileServerError else {
            return .transient
        }
        let text = server.text
        if text.hasPrefix("FILE_REFERENCE_") || text.hasPrefix("FILEREF_") {
            return .referenceExpired
        }
        if let dc = number(after: "FILE_MIGRATE_", in: text) {
            return .migrate(dc: dc)
        }
        if let seconds = number(after: tlkLit("wgulewgdfahtfmjpidbhslglvevjvyi"), in: text) ?? number(after: "FLOOD_WAIT_", in: text) {
            return .floodWait(seconds: seconds)
        }
        if let part = number(after: "FILE_PART_", in: text), text.hasSuffix("_MISSING") {
            return .partMissing(part)
        }
        if text == tlkLit("tp7chaavswhoafjxqx47r3avhuxdy") || text == "CDN_METHOD_INVALID" || text == "REQUEST_TOKEN_INVALID" {
            return .cdnRestart
        }
        if server.code >= 500 || server.code == -503 || text == "TIMEOUT" {
            return .transient
        }
        return .fatal(text)
    }

    /// The number after `prefix` in `text` ("FILE_MIGRATE_4" → 4; "FILE_PART_3_MISSING" → 3).
    private static func number(after prefix: String, in text: String) -> Int32? {
        guard text.hasPrefix(prefix) else {
            return nil
        }
        let digits = text.dropFirst(prefix.count).prefix { $0.isASCII && $0.isNumber }
        return Int32(digits)
    }
}

/// How hard a transfer tries before it fails.
public struct TlkFileRetryPolicy: Hashable, Sendable {
    /// Network failures in a row for one part.
    public var maxNetworkRetries: Int
    /// Reference refreshes for one part (a fresh reference that expires again means the file is gone).
    public var maxReferenceRefreshes: Int
    /// Data center moves for one part.
    public var maxMigrations: Int
    /// The longest flood wait to sit out; a longer one fails the transfer.
    public var maxFloodWait: Int32
    /// The first back-off, doubled per retry up to `maxBackoff`.
    public var firstBackoff: Double
    public var maxBackoff: Double
    /// Whether downloads may follow CDN redirects.
    public var allowsCdn: Bool

    public init(
        maxNetworkRetries: Int = 6,
        maxReferenceRefreshes: Int = 2,
        maxMigrations: Int = 3,
        maxFloodWait: Int32 = 60,
        firstBackoff: Double = 0.5,
        maxBackoff: Double = 8.0,
        allowsCdn: Bool = true
    ) {
        self.maxNetworkRetries = maxNetworkRetries
        self.maxReferenceRefreshes = maxReferenceRefreshes
        self.maxMigrations = maxMigrations
        self.maxFloodWait = maxFloodWait
        self.firstBackoff = firstBackoff
        self.maxBackoff = maxBackoff
        self.allowsCdn = allowsCdn
    }

    /// The wait before network retry number `attempt` (0-based).
    public func backoff(attempt: Int) -> Double {
        var value = self.firstBackoff
        var step = 0
        while step < attempt && value < self.maxBackoff {
            value *= 2.0
            step += 1
        }
        return min(value, self.maxBackoff)
    }
}

/// Waits; tests pass one that returns at once and records the waits.
public typealias TlkFileSleep = @Sendable (_ seconds: Double) async throws -> Void

public enum TlkFileClock {
    /// The real wait (throws when the task is cancelled).
    public static let system: TlkFileSleep = { seconds in
        if seconds > 0 {
            try await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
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
