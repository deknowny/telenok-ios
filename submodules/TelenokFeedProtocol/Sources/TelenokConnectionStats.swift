import Foundation

/// The MTProto engine's connection counters on their way to the feed server: mthell sends a window of counters per
/// FakeTLS hello profile and route kind every 10 minutes or so (`MTEventKindHelloStats`, garvis
/// `crates/telegram/mthell-engine-ffi/src/hello_stats.rs`), MTProtoRustEngine's `RustHelloStats` keeps the windows in
/// UserDefaults, and the feed adds them up into one `connection` line of its events batch about once an hour
/// (`POST /v1/events`, telenok/server/src/conn_stats.rs):
///
/// `{"type":"connection","event":{"build":"100029","from":"…Z","to":"…Z","rows":[{"hello":"apple","route":"public",
/// "attempts":12,"ok":9,"failed":3,"hello_failed":2,"dropped":1,"frozen":0}]}}`
///
/// Counters only: labels are fixed words of the engine (anything else is dropped here), no address, proxy, network or
/// operator. The line stays under `maxLineBytes` (the rows with the fewest attempts go first), so it also fits the
/// inline fallback.
public enum TelenokConnectionStats {
    /// The engine's windows (RustHelloStats.key in MTProtoRustEngine: the same name there, without the dependency):
    /// `[{"seq": Int, "data": Data}]`, never written here.
    public static let windowsKey = "telenok.helloStats.v1"
    /// The last window sequence number that went into a line.
    public static let sentSeqKey = "telenok.helloStats.sentSeq.v1"
    /// When the last line went (unix seconds).
    public static let sentAtKey = "telenok.helloStats.sentAt.v1"
    /// A line at most this often.
    public static let period: Double = 3600.0
    public static let maxLineBytes = 2048
    /// A counter at most (the server's MAX_COUNT).
    public static let maxCount = 100_000

    public struct Row: Equatable {
        public let hello: String
        public let route: String
        public var attempts: Int
        public var ok: Int
        public var failed: Int
        public var helloFailed: Int
        public var dropped: Int
        public var frozen: Int

        public init(hello: String, route: String, attempts: Int = 0, ok: Int = 0, failed: Int = 0, helloFailed: Int = 0, dropped: Int = 0, frozen: Int = 0) {
            self.hello = hello
            self.route = route
            self.attempts = attempts
            self.ok = ok
            self.failed = failed
            self.helloFailed = helloFailed
            self.dropped = dropped
            self.frozen = frozen
        }

        mutating func add(_ other: Row) {
            let sum = { (a: Int, b: Int) in min(TelenokConnectionStats.maxCount, a + b) }
            self.attempts = sum(self.attempts, other.attempts)
            self.ok = sum(self.ok, other.ok)
            self.failed = sum(self.failed, other.failed)
            self.helloFailed = sum(self.helloFailed, other.helloFailed)
            self.dropped = sum(self.dropped, other.dropped)
            self.frozen = sum(self.frozen, other.frozen)
        }
    }

    /// The windows after the last sent one, added up.
    public struct Summary: Equatable {
        public let from: Date
        public let to: Date
        /// By hello, then route.
        public let rows: [Row]
        /// The newest window's sequence number in it.
        public let lastSeq: Int

        public init(from: Date, to: Date, rows: [Row], lastSeq: Int) {
            self.from = from
            self.to = to
            self.rows = rows
            self.lastSeq = lastSeq
        }
    }

    /// A label of the engine: lowercase ASCII letters, digits, `-` and `_`, at most 32.
    static func isLabel(_ value: String) -> Bool {
        return !value.isEmpty && value.utf8.count <= 32 && value.utf8.allSatisfy { byte in
            (byte >= 0x61 && byte <= 0x7a) || (byte >= 0x30 && byte <= 0x39) || byte == 0x2d || byte == 0x5f
        }
    }

    /// One engine window (format 1); nil for anything else.
    static func parse(_ data: Data) -> (from: Date, to: Date, rows: [Row])? {
        guard let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any], (object["v"] as? Int) == 1, let from = object["from"] as? Double, let to = object["to"] as? Double, let items = object["rows"] as? [[String: Any]] else {
            return nil
        }
        var rows: [Row] = []
        for item in items {
            guard let hello = item["hello"] as? String, let route = item["route"] as? String, TelenokConnectionStats.isLabel(hello), TelenokConnectionStats.isLabel(route) else {
                continue
            }
            let count = { (key: String) -> Int in min(TelenokConnectionStats.maxCount, max(0, item[key] as? Int ?? 0)) }
            rows.append(Row(hello: hello, route: route, attempts: count("attempts"), ok: count("ok"), failed: count("failed"), helloFailed: count("hello_failed"), dropped: count("dropped"), frozen: count("frozen")))
        }
        return (Date(timeIntervalSince1970: from), Date(timeIntervalSince1970: to), rows)
    }

    /// Adds up the kept windows with a sequence number above `after`; nil when none is new.
    public static func summarize(windows: [[String: Any]], after: Int) -> Summary? {
        var byKey: [String: Row] = [:]
        var from: Date?
        var to: Date?
        var lastSeq = after
        for window in windows {
            guard let seq = window["seq"] as? Int, seq > after else {
                continue
            }
            lastSeq = max(lastSeq, seq)
            guard let data = window["data"] as? Data, let parsed = TelenokConnectionStats.parse(data) else {
                continue
            }
            from = min(from ?? parsed.from, parsed.from)
            to = max(to ?? parsed.to, parsed.to)
            for row in parsed.rows {
                let key = row.hello + "\u{0}" + row.route
                if var current = byKey[key] {
                    current.add(row)
                    byKey[key] = current
                } else {
                    byKey[key] = row
                }
            }
        }
        if lastSeq == after {
            return nil
        }
        let rows = byKey.values.sorted { ($0.hello, $0.route) < ($1.hello, $1.route) }
        return Summary(from: from ?? Date(), to: to ?? Date(), rows: rows, lastSeq: lastSeq)
    }

    /// The events line, keys sorted; nil without rows. Rows with the fewest attempts are left out until it fits
    /// `maxLineBytes`.
    public static func line(_ summary: Summary, build: String) -> String? {
        var rows = summary.rows.filter { $0.attempts + $0.ok + $0.failed + $0.dropped + $0.frozen > 0 }
        let cleanBuild = build.utf8.count <= 32 && build.unicodeScalars.allSatisfy({ CharacterSet.alphanumerics.contains($0) && $0.isASCII || $0 == "." || $0 == "-" || $0 == "_" }) ? build : ""
        while !rows.isEmpty {
            let object: [String: Any] = [
                "type": "connection",
                "event": [
                    "from": TelenokFeedAPI.formatDate(summary.from),
                    "to": TelenokFeedAPI.formatDate(summary.to),
                    "build": cleanBuild,
                    "rows": rows.map { row -> [String: Any] in
                        return [
                            "hello": row.hello,
                            "route": row.route,
                            "attempts": row.attempts,
                            "ok": row.ok,
                            "failed": row.failed,
                            "hello_failed": row.helloFailed,
                            "dropped": row.dropped,
                            "frozen": row.frozen
                        ]
                    }
                ] as [String: Any]
            ]
            if let data = try? JSONSerialization.data(withJSONObject: object, options: [.sortedKeys]), let line = String(data: data, encoding: .utf8) {
                if data.count <= TelenokConnectionStats.maxLineBytes {
                    return line
                }
            } else {
                return nil
            }
            guard let fewest = rows.indices.min(by: { rows[$0].attempts < rows[$1].attempts }) else {
                return nil
            }
            rows.remove(at: fewest)
        }
        return nil
    }

    /// Whether a line may go: never sent, or a `period` ago (or a clock that went back).
    public static func isDue(lastSent: Double?, now: Double) -> Bool {
        guard let lastSent else {
            return true
        }
        return now - lastSent >= TelenokConnectionStats.period || now < lastSent
    }

    /// The line due now from `defaults` (nil when it is not time yet or nothing new came), and the sequence number to
    /// mark with `markSent` once it is in the outbox.
    public static func due(defaults: UserDefaults, now: Double, build: String) -> (line: String?, seq: Int)? {
        guard TelenokConnectionStats.isDue(lastSent: defaults.object(forKey: TelenokConnectionStats.sentAtKey) as? Double, now: now) else {
            return nil
        }
        let windows = defaults.array(forKey: TelenokConnectionStats.windowsKey) as? [[String: Any]] ?? []
        let sent = defaults.integer(forKey: TelenokConnectionStats.sentSeqKey)
        // The engine's list restarted (a reinstall keeps no defaults, but a cleared list does): start over.
        let newest = windows.compactMap { $0["seq"] as? Int }.max() ?? 0
        let after = newest < sent ? 0 : sent
        guard let summary = TelenokConnectionStats.summarize(windows: windows, after: after) else {
            return nil
        }
        return (TelenokConnectionStats.line(summary, build: build), summary.lastSeq)
    }

    public static func markSent(defaults: UserDefaults, seq: Int, now: Double) {
        defaults.set(seq, forKey: TelenokConnectionStats.sentSeqKey)
        defaults.set(now, forKey: TelenokConnectionStats.sentAtKey)
    }
}
