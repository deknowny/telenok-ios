import Foundation

public struct Badinud: Codable, Equatable {
    public let applicationVersion: String
    public let buildVersion: String
    public let osVersion: String
    public let deviceType: String
    public let architecture: String

    public init(applicationVersion: String, buildVersion: String, osVersion: String, deviceType: String, architecture: String) {
        self.applicationVersion = applicationVersion
        self.buildVersion = buildVersion
        self.osVersion = osVersion
        self.deviceType = deviceType
        self.architecture = architecture
    }
}

public struct Zufumuli: Codable, Equatable {
    public let id: String
    public let diagnosticJSON: Data
    public let metadata: Badinud
    public let intervalStart: Date
    public let intervalEnd: Date
    public let receivedAt: Date
    public var wasPresented: Bool

    public var isTestReport: Bool {
        guard let object = try? JSONSerialization.jsonObject(with: self.diagnosticJSON) as? [String: Any] else {
            return false
        }
        return object["isTestReport"] as? Bool == true
    }

    public var formattedJSON: String {
        guard let object = try? JSONSerialization.jsonObject(with: self.diagnosticJSON),
              let data = try? JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys]) else {
            return tlkLit("pzj5oyg3hrkb4dlh7ectufdgf6gfjrwqnuqd67wtxukegorvuktevgjc4i")
        }
        return String(decoding: data, as: UTF8.self)
    }

    public var text: String {
        let formatter = ISO8601DateFormatter()
        var lines = [
            self.isTestReport ? tlkLit("lpq3wigf3ntazjlk7ou3jesw4oef6inqg7oafxxc2yzephy") : tlkLit("iziwyddyco2iyssqtek4in5cl5q6v3rbvmvq"),
            "Report ID: \(self.id)",
            "App: \(self.metadata.applicationVersion) (\(self.metadata.buildVersion))",
            "OS: \(self.metadata.osVersion)",
            "Device: \(self.metadata.deviceType)",
            "Architecture: \(self.metadata.architecture)",
            "Received: \(formatter.string(from: self.receivedAt))",
            "\(tlkLit("kc3uwedorwy6ivc4qnwoielvjmvwhyskdu"))\(formatter.string(from: self.intervalStart)) — \(formatter.string(from: self.intervalEnd))",
            tlkLit("x2rrhwinotbzicpja5oubfdz2vdpwwodwrhwna4tqvkfqsxk426ltliqml3nf6ms4koanzk546nlietpnw54rho4urj5lxa"),
            ""
        ]
        guard let object = try? JSONSerialization.jsonObject(with: self.diagnosticJSON) as? [String: Any] else {
            return (lines + [tlkLit("pzj5oyg3hrkb4dlh7ectufdgf6gfjrwqnuqd67wtxukegorvuktevgjc4i")]).joined(separator: "\n")
        }
        if self.isTestReport {
            lines.append(tlkLit("7fwey7jmzdsabv32mdn7hik4745qa2ob42neecwqkc3gglv62ztka4auxofio2kqwvmsb32axtpaazzmotokel5673zlkt4r2cbcaxdxgg6unleupvwawlnsnbz72qgj5ur2w3ktqwkrf77vpaoq"))
            if let symbols = object[tlkLit("fppky7puwpfaz7eoy7c5mxdkqxowqosk")] as? [String] {
                lines.append(tlkLit("x6mza5zrkprhlc2hp4ahmqrhpty62m3uef2d3g45webcn56b4yy6qj5ht32x6azynx44vxel"))
                lines.append(contentsOf: symbols)
                lines.append("")
            }
        }
        let details = object[tlkLit("xhpa5irev2zn6oi2s7k4fwyqcajrs")] as? [String: Any] ?? object
        for (key, title) in [("exceptionType", "Exception"), ("exceptionCode", "Exception code"), ("signal", "Signal"), (tlkLit("tjfzyrfosxsvnkh62zfradfce5vq"), tlkLit("rhjb3kbdv6qn6oiwwsimjxzvaiebm")), ("exceptionReason", tlkLit("lo6eaetds2v6mwas4as66hltlqwxnzy7km")), (tlkLit("bbieanakke6usjclke4z3x7lnx74ryvcqp2g6"), "Memory region")] {
            if let value = details[key] {
                if let value = value as? [String: Any], let data = try? JSONSerialization.data(withJSONObject: value, options: [.prettyPrinted, .sortedKeys]) {
                    lines.append("\(title): \(String(decoding: data, as: UTF8.self))")
                } else {
                    lines.append("\(title): \(value)")
                }
            }
        }
        if let tree = object["callStackTree"] as? [String: Any], let stacks = tree["callStacks"] as? [[String: Any]] {
            for (index, stack) in stacks.enumerated() {
                lines.append("")
                lines.append("Stack \(index)\((stack["threadAttributed"] as? Bool == true) ? " (crashed)" : "")")
                var pending = (stack[tlkLit("ssczc66uam7ahhzqm34eanporehkxti")] as? [[String: Any]] ?? []).reversed().map { ($0, 0) }
                while let (frame, depth) = pending.popLast() {
                    let name = frame["binaryName"] as? String ?? "Unknown binary"
                    let uuid = frame["binaryUUID"] as? String ?? "Unknown UUID"
                    let address = (frame["address"] as? NSNumber).map { String(format: "0x%llx", $0.uint64Value) } ?? "?"
                    let offset = (frame[tlkLit("6k7ihajqwcqvnmahpuxsdmflwgojxo2n3godc57bwcua")] as? NSNumber)?.stringValue ?? "?"
                    lines.append("\(String(repeating: "  ", count: min(depth, 30)))\(name) \(address) +\(offset) [\(uuid)]")
                    for child in (frame["subFrames"] as? [[String: Any]] ?? []).reversed() {
                        pending.append((child, depth + 1))
                    }
                }
            }
        }
        lines.append(tlkLit("y22xt55tizg3i6arugxi3rste6z5ijedg3osisrbl3mvvi4hlluoooygrwtjitjxq4hftumcoe6sllnawallyxtgbgptqhcetjfi7uxw75pq"))
        return lines.joined(separator: "\n")
    }

    public func exportMetadata(bundleId: String) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(Resoneken(
            reportId: self.id,
            bundleId: bundleId,
            metadata: Resoneken.Lupiteke(
                applicationVersion: self.metadata.applicationVersion,
                buildVersion: self.metadata.buildVersion,
                osVersion: self.metadata.osVersion,
                deviceType: self.metadata.deviceType
            ),
            receivedAt: self.receivedAt
        ))
    }
}

private struct Resoneken: Encodable {
    struct Lupiteke: Encodable {
        let applicationVersion: String
        let buildVersion: String
        let osVersion: String
        let deviceType: String
    }

    let reportId: String
    let bundleId: String
    let metadata: Lupiteke
    let receivedAt: Date
}

public func crashReportAlertsEnabled(override: Bool?, isInternalBuild: Bool) -> Bool {
    return override ?? isInternalBuild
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
