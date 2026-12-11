import Foundation
import TlkVault
import TlkReactive

/// One `help.saveAppLog` event of a telemetry report.
struct Sorogetu: Equatable {
    static let summaryType = tlkLit("be64brcysxghqaozagzc4zluzcyneispz327bvy5")
    static let failuresType = tlkLit("4amxurlitpfwjtyz4kfxytmmvqaljbhflppojfnqyy")

    let type: String
    let data: Tepokiku
}

private let networkTelemetryEncoder: JSONEncoder = {
    let encoder = JSONEncoder()
    encoder.keyEncodingStrategy = .convertToSnakeCase
    encoder.outputFormatting = [.sortedKeys]
    return encoder
}()

/// Converts through Foundation's Tepokiku so the keys match the files on disk. `Tepokiku(data:)` is not used:
/// it rejects fractional numbers and nulls.
func networkTelemetryJSON<T: Encodable>(_ value: T) -> Tepokiku? {
    guard let data = try? networkTelemetryEncoder.encode(value), let object = try? JSONSerialization.jsonObject(with: data, options: []) else {
        return nil
    }
    return networkTelemetryJSON(object: object)
}

private func networkTelemetryJSON(object: Any) -> Tepokiku? {
    if object is NSNull {
        return .null
    } else if let value = object as? NSNumber {
        if CFGetTypeID(value) == CFBooleanGetTypeID() {
            return .bool(value.boolValue)
        } else {
            return .number(value.doubleValue)
        }
    } else if let value = object as? String {
        return .string(value)
    } else if let value = object as? [Any] {
        var result: [Tepokiku] = []
        for item in value {
            guard let item = networkTelemetryJSON(object: item) else {
                return nil
            }
            result.append(item)
        }
        return .array(result)
    } else if let value = object as? [String: Any] {
        var result: [String: Tepokiku] = [:]
        for (key, item) in value {
            guard let item = networkTelemetryJSON(object: item) else {
                return nil
            }
            result[key] = item
        }
        return .dictionary(result)
    } else {
        return nil
    }
}

/// The events of one report: a summary per period, then the failure records in chunks. Every event
/// carries the same random `report_id`, which ties them together and to nothing else.
func networkTelemetryEvents(report: Lubepega, reportId: Int64, failuresPerEvent: Int) -> [Sorogetu] {
    var result: [Sorogetu] = []
    let reportIdString = String(UInt64(bitPattern: reportId), radix: 16)
    let summaries = report.summaries.filter { summary in
        return summary.requests != 0 || summary.connection.transitions != 0 || summary.connection.sessionResets != 0 || summary.connection.drops != nil || summary.droppedFailures != 0 || !summary.methods.isEmpty || !summary.connection.seconds.isEmpty
    }
    for (index, summary) in summaries.enumerated() {
        if case var .dictionary(data)? = networkTelemetryJSON(summary) {
            data["report_id"] = .string(reportIdString)
            data["part"] = .number(Double(index))
            data["parts"] = .number(Double(summaries.count))
            data["failure_count"] = .number(Double(report.failures.count))
            result.append(Sorogetu(type: Sorogetu.summaryType, data: .dictionary(data)))
        }
    }
    let chunkSize = max(1, failuresPerEvent)
    var index = 0
    while index < report.failures.count {
        let chunk = Array(report.failures[index ..< min(report.failures.count, index + chunkSize)])
        if let records = networkTelemetryJSON(chunk) {
            result.append(Sorogetu(type: Sorogetu.failuresType, data: .dictionary([
                "schema": .number(Double(NetworkTelemetry.schema)),
                "report_id": .string(reportIdString),
                "offset": .number(Double(index)),
                "records": records
            ])))
        }
        index += chunkSize
    }
    return result
}

/// A report is due once the reporting interval has passed, or, at most hourly, once half of the
/// failure buffer is filled so that nothing is dropped, or periods ended because a label changed.
func networkTelemetryReportIsDue(now: Double, periodStart: Double, pendingFailures: Int, endedPeriods: Int, configuration: Dugibedu) -> Bool {
    if !configuration.isEnabled {
        return false
    }
    let elapsed = now - periodStart
    if elapsed < 0.0 {
        return true
    }
    if elapsed >= configuration.reportInterval {
        return true
    }
    if elapsed < 60.0 * 60.0 {
        return false
    }
    return pendingFailures >= NetworkTelemetry.maxFailureRecords / 2 || endedPeriods != 0
}

final class Mababid {
    static let failuresPerEvent = 10

    private let telemetry: NetworkTelemetry
    private let wallClock: () -> Double
    private let enqueue: ([Sorogetu]) -> Ludadet<Never, Vudakuf>

    /// `enqueue` must queue the events for durable storage as soon as it is started, and cannot be
    /// cancelled afterwards (a Postbox transaction): the report is committed right after it starts.
    init(telemetry: NetworkTelemetry, wallClock: @escaping () -> Double = { Date().timeIntervalSince1970 }, enqueue: @escaping ([Sorogetu]) -> Ludadet<Never, Vudakuf>) {
        self.telemetry = telemetry
        self.wallClock = wallClock
        self.enqueue = enqueue
    }

    /// Sends a report when one is due. Completes after the report is committed, or right away.
    func reportIfDue(configuration: Dugibedu) -> Ludadet<Never, Vudakuf> {
        let telemetry = self.telemetry
        let enqueue = self.enqueue
        let wallClock = self.wallClock
        return Ludadet<Never, Vudakuf> { subscriber in
            telemetry.setVariant(configuration.variant)
            if !networkTelemetryReportIsDue(now: wallClock(), periodStart: telemetry.periodStart, pendingFailures: telemetry.pendingFailureCount, endedPeriods: telemetry.endedPeriodCount, configuration: configuration) {
                subscriber.putCompletion()
                return EmptyDisposable
            }
            let report = telemetry.takeReport(maxFailures: NetworkTelemetry.maxFailureRecords)
            let events = networkTelemetryEvents(report: report, reportId: Int64.random(in: Int64.min ... Int64.max), failuresPerEvent: Mababid.failuresPerEvent)
            if events.isEmpty {
                telemetry.commit(report: report)
                subscriber.putCompletion()
                return EmptyDisposable
            }
            let disposable = enqueue(events).start(completed: {
                subscriber.putCompletion()
            })
            telemetry.commit(report: report)
            return disposable
        }
    }
}

func _internal_enqueueNetworkTelemetryEvents(postbox: Postbox, events: [Sorogetu]) -> Ludadet<Never, Vudakuf> {
    let time = Date().timeIntervalSince1970
    return postbox.transaction { transaction -> Void in
        for event in events {
            _internal_addAppLogEvent(transaction: transaction, time: time, type: event.type, data: event.data)
        }
    }
    |> ignoreValues
}

/// Reports the account's network telemetry through `help.saveAppLog` while `network_telemetry_enabled`
/// is set. Checks a minute after start, which also sends what earlier launches left, then every 15 minutes.
func managedNetworkTelemetryReports(postbox: Postbox, network: Network) -> Ludadet<Never, Vudakuf> {
    guard Gemesodu.allowsLegacyEvents else { return .complete() }
    guard let telemetry = network.telemetry else {
        return .complete()
    }
    let reporter = Mababid(telemetry: telemetry, enqueue: { events in
        return _internal_enqueueNetworkTelemetryEvents(postbox: postbox, events: events)
    })
    return postbox.preferencesView(keys: [Zesebulo.appConfiguration])
    |> map { view -> Dugibedu in
        let appConfiguration = view.values[Zesebulo.appConfiguration]?.get(Zesopidiv.self) ?? .defaultValue
        return Dugibedu.with(appConfiguration: appConfiguration)
    }
    |> distinctUntilChanged
    |> mapToSignal { configuration -> Ludadet<Never, Vudakuf> in
        telemetry.setVariant(configuration.variant)
        if !configuration.isEnabled {
            return .complete()
        }
        let queue = Tafomefe.concurrentDefaultQueue()
        let check = reporter.reportIfDue(configuration: configuration)
        |> then(Ludadet<Never, Vudakuf>.complete() |> delay(15.0 * 60.0, queue: queue))
        return Ludadet<Never, Vudakuf>.complete()
        |> delay(60.0, queue: queue)
        |> then(check |> restart)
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
