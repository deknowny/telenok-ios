import Foundation

/// H.264 framing between VideoToolbox (AVCC: NAL units with a big-endian length prefix) and the
/// engine (Annex B: NAL units after 00 00 00 01 start codes, what str0m packetizes).
public enum TelenokRustCallAnnexB {
    public static let startCode: [UInt8] = [0, 0, 0, 1]

    /// AVCC → Annex B; nil when a length runs past the end.
    public static func annexB(fromAVCC data: Data, lengthSize: Int = 4) -> Data? {
        guard (1 ... 4).contains(lengthSize) else {
            return nil
        }
        let bytes = [UInt8](data)
        var out = Data(capacity: bytes.count + 16)
        var index = 0
        while index < bytes.count {
            guard index + lengthSize <= bytes.count else {
                return nil
            }
            var length = 0
            for i in 0 ..< lengthSize {
                length = (length << 8) | Int(bytes[index + i])
            }
            index += lengthSize
            guard length > 0, index + length <= bytes.count else {
                return nil
            }
            out.append(contentsOf: startCode)
            out.append(contentsOf: bytes[index ..< index + length])
            index += length
        }
        return out
    }

    /// The NAL units of an Annex B stream (3- or 4-byte start codes), without the start codes.
    public static func nalUnits(inAnnexB data: Data) -> [Data] {
        let bytes = [UInt8](data)
        var starts: [(payload: Int, code: Int)] = []
        var i = 0
        while i + 2 < bytes.count {
            if bytes[i] == 0 && bytes[i + 1] == 0 && bytes[i + 2] == 1 {
                let code = (i > 0 && bytes[i - 1] == 0) ? i - 1 : i
                starts.append((i + 3, code))
                i += 3
            } else {
                i += 1
            }
        }
        var units: [Data] = []
        for (n, start) in starts.enumerated() {
            let end = n + 1 < starts.count ? starts[n + 1].code : bytes.count
            if end > start.payload {
                units.append(Data(bytes[start.payload ..< end]))
            }
        }
        return units
    }

    /// Annex B → AVCC with 4-byte lengths (what VTDecompressionSession takes), leaving out SPS/PPS.
    public static func avcc(fromAnnexB data: Data) -> Data {
        var out = Data()
        for unit in nalUnits(inAnnexB: data) where !isParameterSet(unit) {
            var length = UInt32(unit.count).bigEndian
            withUnsafeBytes(of: &length) { out.append(contentsOf: $0) }
            out.append(unit)
        }
        return out
    }

    /// The NAL unit type (low 5 bits of the first byte): 7 SPS, 8 PPS, 5 IDR.
    public static func nalType(_ unit: Data) -> UInt8? {
        return unit.first.map { $0 & 0x1f }
    }

    public static func isParameterSet(_ unit: Data) -> Bool {
        let type = nalType(unit)
        return type == 7 || type == 8
    }

    /// SPS and PPS of an access unit, when it carries them (keyframes).
    public static func parameterSets(inAnnexB data: Data) -> (sps: Data, pps: Data)? {
        let units = nalUnits(inAnnexB: data)
        guard let sps = units.first(where: { nalType($0) == 7 }), let pps = units.first(where: { nalType($0) == 8 }) else {
            return nil
        }
        return (sps, pps)
    }
}

/// Orders incoming Opus packets by RTP time for the speaker: holds up to `depth` packets, hands them
/// out oldest first, drops repeats and packets older than the last one played. Single-threaded.
public struct TelenokRustCallJitterBuffer {
    public struct Packet: Equatable {
        public let rtpTime: UInt64
        public let data: Data

        public init(rtpTime: UInt64, data: Data) {
            self.rtpTime = rtpTime
            self.data = data
        }
    }

    public let depth: Int
    private var packets: [Packet] = []
    private var lastPlayed: UInt64?

    public init(depth: Int = 3) {
        self.depth = max(1, depth)
    }

    public var count: Int {
        return self.packets.count
    }

    public mutating func push(_ packet: Packet) {
        if let lastPlayed = self.lastPlayed, packet.rtpTime <= lastPlayed {
            return
        }
        if self.packets.contains(where: { $0.rtpTime == packet.rtpTime }) {
            return
        }
        let index = self.packets.firstIndex(where: { $0.rtpTime > packet.rtpTime }) ?? self.packets.count
        self.packets.insert(packet, at: index)
        // Too deep: the oldest goes now rather than the delay growing.
        while self.packets.count > self.depth * 4 {
            self.lastPlayed = self.packets.removeFirst().rtpTime
        }
    }

    /// The next packet once `depth` are waiting (or any, when `draining`).
    public mutating func pop(draining: Bool = false) -> Packet? {
        guard !self.packets.isEmpty, draining || self.packets.count >= self.depth else {
            return nil
        }
        let packet = self.packets.removeFirst()
        self.lastPlayed = packet.rtpTime
        return packet
    }
}

/// Which local addresses become host candidates.
public enum TelenokRustCallAddresses {
    public struct Interface: Equatable {
        public let name: String
        public let address: String
        public let isIPv6: Bool
        public let isUp: Bool
        public let isLoopback: Bool

        public init(name: String, address: String, isIPv6: Bool, isUp: Bool, isLoopback: Bool) {
            self.name = name
            self.address = address
            self.isIPv6 = isIPv6
            self.isUp = isUp
            self.isLoopback = isLoopback
        }
    }

    /// Up, not loopback, not link-local (fe80::, 169.254.), no VPN tunnels (utun, ipsec): Wi-Fi and
    /// cellular first, IPv4 before IPv6 for the same interface; one address per interface and family.
    public static func candidates(_ interfaces: [Interface]) -> [Interface] {
        var seen = Set<String>()
        let usable = interfaces.filter { item in
            guard item.isUp, !item.isLoopback else {
                return false
            }
            if item.name.hasPrefix("utun") || item.name.hasPrefix("ipsec") || item.name.hasPrefix("awdl") || item.name.hasPrefix("llw") {
                return false
            }
            let lower = item.address.lowercased()
            if lower.hasPrefix("fe80:") || lower.hasPrefix("169.254.") {
                return false
            }
            return true
        }
        func rank(_ item: Interface) -> Int {
            let base: Int
            if item.name.hasPrefix("en") {
                base = 0
            } else if item.name.hasPrefix("pdp_ip") {
                base = 2
            } else {
                base = 4
            }
            return base + (item.isIPv6 ? 1 : 0)
        }
        // Stable: equal ranks keep the system's order.
        let ordered = usable.enumerated().sorted(by: { lhs, rhs in
            let (l, r) = (rank(lhs.element), rank(rhs.element))
            return l != r ? l < r : lhs.offset < rhs.offset
        }).map { $0.element }
        return ordered.filter { item in
            seen.insert("\(item.name)/\(item.isIPv6)").inserted
        }
    }
}
