import Foundation

/// One server of the call as OngoingCallContext describes it (`OngoingCallConnectionDescriptionWebrtc`):
/// Telegram's `phoneConnectionWebrtc` (STUN/TURN), the network's reflectors (`username == "reflector"`,
/// `password` = hex of the 16-byte peer tag, `reflectorId` ≥ 1) and the relay plan's own TURN.
public struct TelenokRustCallServer: Equatable {
    public var reflectorId: UInt8
    public var hasStun: Bool
    public var hasTurn: Bool
    public var hasTcp: Bool
    public var ip: String
    public var port: Int32
    public var username: String
    public var password: String
    /// The reflector's own port when `ip:port` is the relay plan's local stand-in for it; 0: none.
    public var publicPort: Int32

    public init(reflectorId: UInt8, hasStun: Bool, hasTurn: Bool, hasTcp: Bool, ip: String, port: Int32, username: String, password: String, publicPort: Int32 = 0) {
        self.reflectorId = reflectorId
        self.hasStun = hasStun
        self.hasTurn = hasTurn
        self.hasTcp = hasTcp
        self.ip = ip
        self.port = port
        self.username = username
        self.password = password
        self.publicPort = publicPort
    }
}

/// What the engine gets from the call's servers (docs/calls-rust.md, step 2): STUN servers,
/// TURN servers and Telegram's UDP reflectors. TCP entries are left out (the engine has UDP only;
/// the TCP signaling reflector is OngoingCallContext's `CallSignalingConnectionManager`).
public struct TelenokRustCallRelays: Equatable {
    public struct Endpoint: Equatable {
        public var ip: String
        public var port: UInt16
    }

    public struct Turn: Equatable {
        public var ip: String
        public var port: UInt16
        public var username: String
        public var password: String
    }

    public struct Reflector: Equatable {
        public var serverId: UInt8
        public var ip: String
        public var port: UInt16
        /// 0, or the reflector's own port behind a local stand-in.
        public var publicPort: UInt16
        public var peerTag: Data
    }

    public var stun: [Endpoint] = []
    public var turn: [Turn] = []
    public var reflectors: [Reflector] = []

    public init() {
    }

    /// The servers in their order, duplicates dropped; only IP literals and valid ports.
    public static func plan(_ servers: [TelenokRustCallServer]) -> TelenokRustCallRelays {
        var result = TelenokRustCallRelays()
        for server in servers {
            guard !server.hasTcp, isIPLiteral(server.ip), server.port > 0, server.port <= Int32(UInt16.max) else {
                continue
            }
            let port = UInt16(server.port)
            if server.username == "reflector" {
                guard server.reflectorId > 0, server.hasTurn, let tag = hexData(server.password), tag.count == 16 else {
                    continue
                }
                let publicPort = server.publicPort > 0 && server.publicPort <= Int32(UInt16.max) ? UInt16(server.publicPort) : 0
                let reflector = Reflector(serverId: server.reflectorId, ip: server.ip, port: port, publicPort: publicPort, peerTag: tag)
                if !result.reflectors.contains(reflector) {
                    result.reflectors.append(reflector)
                }
                continue
            }
            if server.hasTurn {
                let turn = Turn(ip: server.ip, port: port, username: server.username, password: server.password)
                if !result.turn.contains(turn) {
                    result.turn.append(turn)
                }
            }
            if server.hasStun {
                let stun = Endpoint(ip: server.ip, port: port)
                if !result.stun.contains(stun) {
                    result.stun.append(stun)
                }
            }
        }
        return result
    }

    static func isIPLiteral(_ text: String) -> Bool {
        if text.isEmpty {
            return false
        }
        var v4 = in_addr()
        var v6 = in6_addr()
        return text.withCString { inet_pton(AF_INET, $0, &v4) == 1 || inet_pton(AF_INET6, $0, &v6) == 1 }
    }

    static func hexData(_ text: String) -> Data? {
        let bytes = Array(text.utf8)
        guard bytes.count % 2 == 0 else {
            return nil
        }
        var out = Data(capacity: bytes.count / 2)
        var index = 0
        while index < bytes.count {
            guard let high = nibble(bytes[index]), let low = nibble(bytes[index + 1]) else {
                return nil
            }
            out.append(high << 4 | low)
            index += 2
        }
        return out
    }

    private static func nibble(_ byte: UInt8) -> UInt8? {
        switch byte {
        case UInt8(ascii: "0") ... UInt8(ascii: "9"):
            return byte - UInt8(ascii: "0")
        case UInt8(ascii: "a") ... UInt8(ascii: "f"):
            return byte - UInt8(ascii: "a") + 10
        case UInt8(ascii: "A") ... UInt8(ascii: "F"):
            return byte - UInt8(ascii: "A") + 10
        default:
            return nil
        }
    }
}
