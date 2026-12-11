import Foundation
import Compression

// The feed server's fallback channel (telenok/server/README.md «Запасной канал: inline», src/inline.rs): when our
// HTTPS does not answer and Telegram does, the app asks the feed bot with `messages.getInlineBotResults` (peer: the
// person's own chat) and reads the answer from the results' message texts. Telegram hands the bot the person's id
// with the query, so no token travels. This file is the wire format only; the transport is TelenokFeed's.

/// One query (version `t1`, ASCII, at most 256 bytes).
public enum TelenokInlineCommand: Equatable {
    /// `t1 cfg`: the signed connectivity envelope, as `GET /v1/connectivity` serves it.
    case config
    /// `t1 ev <batch> <i>/<n> <part>`: part `i` of `n` of one deflated `POST /v1/events` body.
    case eventsPart(batch: String, index: Int, count: Int, data: String)

    /// The query text; nil when it would not be a well-formed `t1` command (the server would not answer it).
    public var query: String? {
        let text: String
        switch self {
        case .config:
            text = "t1 cfg"
        case let .eventsPart(batch, index, count, data):
            guard batch.count <= 16, TelenokInlineCodec.isBase64url(batch), TelenokInlineCodec.isBase64url(data), count >= 1, count <= TelenokInlineCodec.maxEventParts, index >= 1, index <= count else {
                return nil
            }
            text = "t1 ev \(batch) \(index)/\(count) \(data)"
        }
        guard text.utf8.count <= TelenokInlineCodec.maxQueryBytes else {
            return nil
        }
        return text
    }
}

/// The payload codec: raw DEFLATE (RFC 1951) then base64url without padding (Apple's `COMPRESSION_ZLIB` is raw
/// DEFLATE, exactly what the server's flate2 `DeflateEncoder`/`DeflateDecoder` read and write).
public enum TelenokInlineCodec {
    public static let maxQueryBytes = 256
    public static let maxEventParts = 64
    /// The largest payload the server sends (deflated), and the largest the app inflates.
    public static let maxPayloadBytes = 512 * 1024
    public static let maxInflatedBytes = 4 * 1024 * 1024

    public static func isBase64url(_ value: String) -> Bool {
        return !value.isEmpty && value.utf8.allSatisfy { byte in
            (byte >= 0x30 && byte <= 0x39) || (byte >= 0x41 && byte <= 0x5A) || (byte >= 0x61 && byte <= 0x7A) || byte == 0x2D || byte == 0x5F
        }
    }

    public static func base64url(_ data: Data) -> String {
        var text = data.base64EncodedString()
        text = text.replacingOccurrences(of: "+", with: "-").replacingOccurrences(of: "/", with: "_")
        while text.hasSuffix("=") {
            text.removeLast()
        }
        return text
    }

    public static func data(base64url text: String) -> Data? {
        guard isBase64url(text) else {
            return nil
        }
        var value = text.replacingOccurrences(of: "-", with: "+").replacingOccurrences(of: "_", with: "/")
        switch value.count % 4 {
        case 0:
            break
        case 2:
            value += "=="
        case 3:
            value += "="
        default:
            return nil
        }
        return Data(base64Encoded: value)
    }

    /// Raw DEFLATE of `data`.
    public static func deflate(_ data: Data) -> Data? {
        if data.isEmpty {
            return nil
        }
        // Incompressible input grows a little; the margin covers the stored blocks' headers.
        let capacity = data.count + data.count / 16 + 256
        var output = Data(count: capacity)
        let written = output.withUnsafeMutableBytes { (destination: UnsafeMutableRawBufferPointer) -> Int in
            return data.withUnsafeBytes { (source: UnsafeRawBufferPointer) -> Int in
                guard let destinationBase = destination.bindMemory(to: UInt8.self).baseAddress, let sourceBase = source.bindMemory(to: UInt8.self).baseAddress else {
                    return 0
                }
                return compression_encode_buffer(destinationBase, capacity, sourceBase, data.count, nil, COMPRESSION_ZLIB)
            }
        }
        guard written > 0 else {
            return nil
        }
        return output.prefix(written)
    }

    /// Inflates raw DEFLATE; nil when it is not DEFLATE or grows past `maxBytes` (a bomb).
    public static func inflate(_ data: Data, maxBytes: Int = TelenokInlineCodec.maxInflatedBytes) -> Data? {
        if data.isEmpty || data.count > maxPayloadBytes {
            return nil
        }
        let capacity = maxBytes + 1
        var output = Data(count: capacity)
        let written = output.withUnsafeMutableBytes { (destination: UnsafeMutableRawBufferPointer) -> Int in
            return data.withUnsafeBytes { (source: UnsafeRawBufferPointer) -> Int in
                guard let destinationBase = destination.bindMemory(to: UInt8.self).baseAddress, let sourceBase = source.bindMemory(to: UInt8.self).baseAddress else {
                    return 0
                }
                return compression_decode_buffer(destinationBase, capacity, sourceBase, data.count, nil, COMPRESSION_ZLIB)
            }
        }
        guard written > 0, written <= maxBytes else {
            return nil
        }
        return output.prefix(written)
    }

    /// The text a payload travels as.
    public static func encode(_ payload: Data) -> String? {
        return deflate(payload).map(base64url)
    }

    public static func decode(_ text: String, maxBytes: Int = TelenokInlineCodec.maxInflatedBytes) -> Data? {
        guard let deflated = data(base64url: text) else {
            return nil
        }
        return inflate(deflated, maxBytes: maxBytes)
    }
}

/// One result's text: `t1 <k>/<n> <slice>`.
public struct TelenokInlineChunk: Equatable {
    public let index: Int
    public let count: Int
    public let slice: String

    public init(index: Int, count: Int, slice: String) {
        self.index = index
        self.count = count
        self.slice = slice
    }
}

/// What one answer (one page of results) says.
public enum TelenokInlineAnswer: Equatable {
    case chunks([TelenokInlineChunk], nextOffset: String?)
    /// `t1 ! <code>`: `unavailable`, `expired`, `too_large`, `busy`, `bad_batch` or the HTTP API's codes.
    case error(String)
    /// No results, or texts that are not this protocol: treated as no answer.
    case malformed

    public static func parse(texts: [String], nextOffset: String?) -> TelenokInlineAnswer {
        if texts.count == 1, texts[0].hasPrefix("t1 ! ") {
            let code = String(texts[0].dropFirst(5)).trimmingCharacters(in: .whitespaces)
            return code.isEmpty ? .malformed : .error(code)
        }
        var chunks: [TelenokInlineChunk] = []
        for text in texts {
            guard text.hasPrefix("t1 ") else {
                return .malformed
            }
            let rest = text.dropFirst(3)
            guard let space = rest.firstIndex(of: " ") else {
                return .malformed
            }
            let head = rest[rest.startIndex ..< space]
            let slice = String(rest[rest.index(after: space)...])
            let numbers = head.split(separator: "/", omittingEmptySubsequences: false)
            guard numbers.count == 2, let index = Int(numbers[0]), let count = Int(numbers[1]), count >= 1, index >= 1, index <= count, TelenokInlineCodec.isBase64url(slice) else {
                return .malformed
            }
            chunks.append(TelenokInlineChunk(index: index, count: count, slice: slice))
        }
        if chunks.isEmpty {
            return .malformed
        }
        let offset = nextOffset.flatMap { $0.isEmpty ? nil : $0 }
        return .chunks(chunks, nextOffset: offset)
    }
}

/// The chunks of one payload, gathered across the answer's pages (Telegram's `next_offset`) and joined in order.
public struct TelenokInlinePayload {
    public static let maxChunks = 256

    private var slices: [Int: String] = [:]
    public private(set) var count: Int?

    public init() {
    }

    /// False when the chunks do not belong together (another count, a different repeat): start again.
    public mutating func add(_ chunks: [TelenokInlineChunk]) -> Bool {
        for chunk in chunks {
            if let count = self.count, count != chunk.count {
                return false
            }
            if chunk.count > TelenokInlinePayload.maxChunks {
                return false
            }
            self.count = chunk.count
            if let existing = self.slices[chunk.index], existing != chunk.slice {
                return false
            }
            self.slices[chunk.index] = chunk.slice
        }
        return true
    }

    public var isComplete: Bool {
        guard let count = self.count else {
            return false
        }
        return self.slices.count == count
    }

    /// The encoded payload, when every chunk is here.
    public var joined: String? {
        guard let count = self.count, self.isComplete else {
            return nil
        }
        var text = ""
        for index in 1 ... count {
            guard let slice = self.slices[index] else {
                return nil
            }
            text += slice
        }
        return text
    }

    /// Joins and decodes.
    public var decoded: Data? {
        return self.joined.flatMap { TelenokInlineCodec.decode($0) }
    }
}

// MARK: - Answers

/// What a `t1 ev` part answers: an ack of a part before the last, or the batch's result.
public enum TelenokInlineEventsReply: Equatable {
    case ack(part: Int, parts: Int, have: Int)
    case result(accepted: Int, rejected: Int)

    public static func decode(_ data: Data) -> TelenokInlineEventsReply? {
        guard let object = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] else {
            return nil
        }
        if let accepted = object["accepted"] as? Int {
            return .result(accepted: accepted, rejected: object["rejected"] as? Int ?? 0)
        }
        if let part = object["part"] as? Int, let parts = object["parts"] as? Int, let have = object["have"] as? Int {
            return .ack(part: part, parts: parts, have: have)
        }
        return nil
    }
}

/// An events batch cut into `t1 ev` queries.
public struct TelenokInlineEventsBatch: Equatable {
    public let id: String
    /// The event lines it carries (the outbox's first `lines.count`).
    public let lines: [String]
    public let queries: [String]

    /// The fewest parts a batch is cut into, at most: the server takes 64, but every part is a query of the 120 a
    /// minute the server allows a person, so batches stay small and a lost one costs little.
    public static let maxParts = 16

    /// A batch of the first lines of `lines` that fits in `maxParts` queries (halving the lines until it does);
    /// nil when not even one line fits.
    public static func make(lines: [String], id: String, maxParts: Int = TelenokInlineEventsBatch.maxParts) -> TelenokInlineEventsBatch? {
        guard !lines.isEmpty, id.count <= 16, TelenokInlineCodec.isBase64url(id) else {
            return nil
        }
        var count = min(lines.count, TelenokFeedOutbox.maxBatch)
        while count >= 1 {
            let taken = Array(lines.prefix(count))
            if let encoded = TelenokInlineCodec.encode(TelenokFeedOutbox.body(taken)), let queries = self.parts(encoded: encoded, id: id), queries.count <= min(maxParts, TelenokInlineCodec.maxEventParts) {
                return TelenokInlineEventsBatch(id: id, lines: taken, queries: queries)
            }
            if count == 1 {
                break
            }
            count = count / 2
        }
        return nil
    }

    /// `t1 ev <id> <i>/<n> <part>` for every part, each within the 256 bytes of a query.
    static func parts(encoded: String, id: String) -> [String]? {
        let characters = Array(encoded.utf8)
        // The prefix with the widest part numbers decides the room left for data; two passes settle `n`'s width.
        var width = 2
        for _ in 0 ..< 2 {
            let room = TelenokInlineCodec.maxQueryBytes - "t1 ev \(id) ".utf8.count - (2 * width + 1) - 1
            guard room > 0 else {
                return nil
            }
            let count = max(1, (characters.count + room - 1) / room)
            let neededWidth = String(count).count
            if neededWidth <= width {
                var queries: [String] = []
                for index in 0 ..< count {
                    let lower = index * room
                    let upper = min(characters.count, lower + room)
                    let slice = String(decoding: characters[lower ..< upper], as: UTF8.self)
                    guard let query = TelenokInlineCommand.eventsPart(batch: id, index: index + 1, count: count, data: slice).query else {
                        return nil
                    }
                    queries.append(query)
                }
                return queries.count <= TelenokInlineCodec.maxEventParts ? queries : nil
            }
            width = neededWidth
        }
        return nil
    }

    /// A fresh batch id: 12 base64url characters.
    public static func newId() -> String {
        var bytes = [UInt8](repeating: 0, count: 9)
        for index in 0 ..< bytes.count {
            bytes[index] = UInt8.random(in: 0 ... 255)
        }
        return TelenokInlineCodec.base64url(Data(bytes))
    }
}

// MARK: - Choosing the channel

/// HTTPS first; when it does not answer (a timeout, a refused or reset connection, not an HTTP status) the feed goes
/// through inline queries until HTTPS is tried again: 30 s after it failed, then twice as long each time it fails
/// again, at most 10 minutes. One request at a time is that probe; the others keep using inline meanwhile.
/// Inline itself backs off the same way after a query nobody answers, so a dead channel is never hammered.
public struct TelenokFeedRoute {
    public enum Path: Equatable {
        case https
        case inline
    }

    public static let firstRetry: Double = 30.0
    public static let maxRetry: Double = 600.0

    public private(set) var isHttpsDown = false
    private var httpsRetryDelay: Double = 0.0
    private var httpsProbeAt: Double = 0.0
    private var isProbing = false

    private var inlineRetryDelay: Double = 0.0
    public private(set) var inlineNotBefore: Double = 0.0

    public init() {
    }

    /// The channel of the next request at `now`.
    public mutating func path(now: Double) -> Path {
        if !self.isHttpsDown {
            return .https
        }
        if !self.isProbing && now >= self.httpsProbeAt {
            self.isProbing = true
            return .https
        }
        return .inline
    }

    /// Whether inline may be asked at `now` (not backing off after a silent query).
    public func isInlineAvailable(now: Double) -> Bool {
        return now >= self.inlineNotBefore
    }

    public mutating func httpsAnswered() {
        self.isHttpsDown = false
        self.isProbing = false
        self.httpsRetryDelay = 0.0
        self.httpsProbeAt = 0.0
    }

    public mutating func httpsUnreachable(now: Double) {
        self.httpsRetryDelay = self.isHttpsDown ? min(TelenokFeedRoute.maxRetry, max(TelenokFeedRoute.firstRetry, self.httpsRetryDelay * 2.0)) : TelenokFeedRoute.firstRetry
        self.isHttpsDown = true
        self.isProbing = false
        self.httpsProbeAt = now + self.httpsRetryDelay
    }

    public mutating func inlineAnswered() {
        self.inlineRetryDelay = 0.0
        self.inlineNotBefore = 0.0
    }

    public mutating func inlineSilent(now: Double) {
        self.inlineRetryDelay = self.inlineRetryDelay == 0.0 ? TelenokFeedRoute.firstRetry : min(TelenokFeedRoute.maxRetry, self.inlineRetryDelay * 2.0)
        self.inlineNotBefore = now + self.inlineRetryDelay
    }

    /// Whether a failed request means «HTTPS does not answer»: no HTTP status at all (a URLError). A 4xx or 5xx is
    /// the server answering.
    public static func isUnreachable(status: Int, error: Error?) -> Bool {
        if status > 0 {
            return false
        }
        guard let error = error as? URLError else {
            return error != nil || status == 0
        }
        return error.code != .cancelled
    }
}

/// The queries one person sends the bot: the server answers at most 120 a minute and stays silent past that, so the
/// app spends at most `perMinute` (a token bucket refilled evenly), leaving the rest for a retry or a second device.
public struct TelenokInlineBudget {
    public let perMinute: Double
    public let burst: Double
    private var tokens: Double
    private var updatedAt: Double?

    public init(perMinute: Double = 60.0, burst: Double = 20.0) {
        self.perMinute = perMinute
        self.burst = burst
        self.tokens = burst
    }

    /// Takes one query's slot: 0 when it may go now, else the seconds to wait (the slot is reserved either way).
    public mutating func take(now: Double) -> Double {
        if let updatedAt = self.updatedAt {
            self.tokens = min(self.burst, self.tokens + max(0.0, now - updatedAt) * self.perMinute / 60.0)
        }
        self.updatedAt = now
        self.tokens -= 1.0
        if self.tokens >= 0.0 {
            return 0.0
        }
        return -self.tokens * 60.0 / self.perMinute
    }
}
