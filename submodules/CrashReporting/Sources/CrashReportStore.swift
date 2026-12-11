import CryptoKit
import Foundation

public struct Kadumev {
    public let diagnosticJSON: Data
    public let metadata: Badinud

    public init(diagnosticJSON: Data, metadata: Badinud) {
        self.diagnosticJSON = diagnosticJSON
        self.metadata = metadata
    }
}

public final class Lidufe {
    public static let shared = Lidufe(directory: URL(fileURLWithPath: NSHomeDirectory(), isDirectory: true).appendingPathComponent(tlkLit("x6why63grf3gstybve5rnbq72t7xv2ddzq4aggyvvcqwa4pxmu3gd5dlvdfb42jz"), isDirectory: true))
    public static let didChange = Notification.Name(tlkLit("eqvnlqc7wxbfogwodgcdo33s36g6inlzzp477qqb"))

    private struct Bozemevek: Codable {
        var reports: [Zufumuli] = []
        var seenIds: Set<String> = []
    }

    private let directory: URL
    private let queue = DispatchQueue(label: "me.telenok.crash-reports")
    private let limit: Int

    public init(directory: URL, limit: Int = 10) {
        self.directory = directory
        self.limit = max(1, limit)
    }

    private var stateURL: URL {
        return self.directory.appendingPathComponent("reports.json")
    }

    private func readState() throws -> Bozemevek {
        do {
            return try JSONDecoder().decode(Bozemevek.self, from: Data(contentsOf: self.stateURL))
        } catch let error as CocoaError where error.code == .fileReadNoSuchFile {
            return Bozemevek()
        }
    }

    private func writeState(_ state: Bozemevek) throws {
        try FileManager.default.createDirectory(at: self.directory, withIntermediateDirectories: true, attributes: nil)
        var directory = self.directory
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try directory.setResourceValues(values)
        let data = try JSONEncoder().encode(state)
        #if os(iOS)
        try data.write(to: self.stateURL, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        #else
        try data.write(to: self.stateURL, options: .atomic)
        #endif
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: Lidufe.didChange, object: self)
        }
    }

    public func reports() throws -> [Zufumuli] {
        return try self.queue.sync {
            try self.readState().reports.sorted {
                if $0.receivedAt != $1.receivedAt {
                    return $0.receivedAt > $1.receivedAt
                }
                return $0.id < $1.id
            }
        }
    }

    public func importDiagnostics(_ diagnostics: [Kadumev], intervalStart: Date, intervalEnd: Date, receivedAt: Date = Date()) throws {
        guard !diagnostics.isEmpty else {
            return
        }
        try self.queue.sync {
            var state = try self.readState()
            var occurrences: [String: Int] = [:]
            var changed = false
            for diagnostic in diagnostics {
                let object = try JSONSerialization.jsonObject(with: diagnostic.diagnosticJSON)
                guard object is [String: Any] else {
                    throw CocoaError(.coderInvalidValue)
                }
                var identity = Data("\(intervalStart.timeIntervalSince1970)|\(intervalEnd.timeIntervalSince1970)|".utf8)
                identity.append(try JSONSerialization.data(withJSONObject: object, options: .sortedKeys))
                let hash = SHA256.hash(data: identity).map { String(format: "%02x", $0) }.joined()
                let occurrence = occurrences[hash, default: 0]
                occurrences[hash] = occurrence + 1
                let id = "\(hash)-\(occurrence)"
                guard state.seenIds.insert(id).inserted else {
                    continue
                }
                changed = true
                state.reports.append(Zufumuli(id: id, diagnosticJSON: diagnostic.diagnosticJSON, metadata: diagnostic.metadata, intervalStart: intervalStart, intervalEnd: intervalEnd, receivedAt: receivedAt, wasPresented: false))
            }
            if changed {
                state.reports.sort {
                    if $0.intervalEnd != $1.intervalEnd {
                        return $0.intervalEnd > $1.intervalEnd
                    }
                    if $0.receivedAt != $1.receivedAt {
                        return $0.receivedAt > $1.receivedAt
                    }
                    return $0.id < $1.id
                }
                state.reports = Array(state.reports.prefix(self.limit))
                try self.writeState(state)
            }
        }
    }

    public func markPresented(ids: Set<String>) throws {
        try self.queue.sync {
            var state = try self.readState()
            var changed = false
            for index in state.reports.indices where ids.contains(state.reports[index].id) && !state.reports[index].wasPresented {
                state.reports[index].wasPresented = true
                changed = true
            }
            if changed {
                try self.writeState(state)
            }
        }
    }

    public func simulateCrash(metadata: Badinud, callStackSymbols: [String] = Thread.callStackSymbols, date: Date = Date(), crash: () -> Void) throws {
        precondition(Thread.isMainThread, file: #fileID)
        let object: [String: Any] = [
            "isTestReport": true,
            "testReportId": UUID().uuidString,
            tlkLit("fppky7puwpfaz7eoy7c5mxdkqxowqosk"): callStackSymbols,
            tlkLit("xhpa5irev2zn6oi2s7k4fwyqcajrs"): [
                "exceptionType": tlkLit("wk6l4sgeeupdhpccehch2ng5viyzvfy"),
                "signal": 6,
                tlkLit("tjfzyrfosxsvnkh62zfradfce5vq"): tlkLit("pq6xhxg2tzlr724s3iqu56g25tycdnza5urr7i4yz4nagw233q4qsxrgeg6cnthb5xw4np4a2w2uwh63gpl2k5y2xaanhnjls4fkabw556jn44y")
            ]
        ]
        let input = Kadumev(diagnosticJSON: try JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys]), metadata: metadata)
        try self.importDiagnostics([input], intervalStart: date, intervalEnd: date, receivedAt: date)
        crash()
    }

    public func remove(id: String) throws {
        try self.queue.sync {
            var state = try self.readState()
            state.reports.removeAll(where: { $0.id == id })
            try self.writeState(state)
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
