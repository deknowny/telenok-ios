import Foundation
import TelenokRelayFFI

public enum TelenokCallRelaySettings {
    public static let modeKey = "telenok.calls.relay.mode"
    /// Test stands only (launch arguments `-telenok.calls.relay.url wss://… -telenok.calls.relay.token t1.…`):
    /// a fixed relay and token instead of the feed server's grant. Debug builds only, and only over TLS
    /// (`wss`/`https`); a release build always takes the feed server's grant.
    public static let urlOverrideKey = "telenok.calls.relay.url"
    public static let tokenOverrideKey = "telenok.calls.relay.token"

    public static var mode: TelenokCallRelayMode {
        get {
            return UserDefaults.standard.string(forKey: modeKey).flatMap(TelenokCallRelayMode.init(rawValue:)) ?? .auto
        }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: modeKey)
        }
    }

    public static var overrideGrant: TelenokCallRelayGrant? {
        #if DEBUG
        let defaults = UserDefaults.standard
        guard let urlString = defaults.string(forKey: urlOverrideKey), let url = URL(string: urlString), url.scheme == "wss" || url.scheme == "https", url.host != nil, let token = defaults.string(forKey: tokenOverrideKey), !token.isEmpty else {
            return nil
        }
        return TelenokCallRelayGrant(url: url, token: token)
        #else
        return nil
        #endif
    }
}

/// Our UDP TURN on node2 (`telenok-turn.service`, OD-294): the step between a direct path and the TLS
/// relay in mode Auto. TURN REST credentials, issued with the relay token; `host` is an IPv4 address.
public struct TelenokCallRelayTurn: Equatable {
    public let host: String
    public let port: Int32
    public let username: String
    public let password: String

    public init(host: String, port: Int32, username: String, password: String) {
        self.host = host
        self.port = port
        self.username = username
        self.password = password
    }

    public var destination: String {
        return "\(self.host):\(self.port)"
    }
}

/// Mode Auto's question: does a STUN Binding request over UDP reach any of `destinations` ("ip:port")
/// within `timeout`? Blocks; call it off the main thread.
public func telenokCallRelayProbe(destinations: [String], timeout: TimeInterval) -> Bool {
    guard !destinations.isEmpty else {
        return false
    }
    return destinations.joined(separator: ",").withCString { dests in
        telenok_relay_probe(dests, UInt32(max(0.0, timeout) * 1000.0))
    }
}

/// A Telegram UDP reflector (`phoneConnection`) for mode Auto's question: "ip:port" (IPv4) and the
/// call's 16-byte peer tag.
public struct TelenokCallRelayReflector {
    public let destination: String
    public let peerTag: Data

    public init(destination: String, peerTag: Data) {
        self.destination = destination
        self.peerTag = peerTag
    }
}

/// Mode Auto's question for reflectors, which do not speak STUN: does a reflector ping over UDP get an
/// answer from any of `reflectors` within `timeout`? The ping is tgcalls' own (v2/ReflectorPort.cpp,
/// SendReflectorHello): peer tag's first 12 bytes ‖ a random tag(4) ‖ 0xff×12 ‖ 0xfe 0xff 0xff 0xff ‖
/// u64 123; an answer starts with the same 12 bytes. The random tag is this probe's own, so the call's
/// ports never meet it. Blocks; call it off the main thread.
public func telenokCallRelayReflectorProbe(reflectors: [TelenokCallRelayReflector], timeout: TimeInterval) -> Bool {
    var targets: [(address: sockaddr_in, tag: [UInt8])] = []
    for reflector in reflectors {
        guard reflector.peerTag.count == 16, let address = telenokIPv4SocketAddress(reflector.destination) else {
            continue
        }
        targets.append((address, [UInt8](reflector.peerTag.prefix(12))))
    }
    if targets.isEmpty {
        return false
    }
    let fd = socket(AF_INET, SOCK_DGRAM, IPPROTO_UDP)
    if fd < 0 {
        return false
    }
    defer {
        close(fd)
    }
    let randomTag = UInt32.random(in: 1 ... UInt32.max)
    for target in targets {
        var packet = target.tag
        withUnsafeBytes(of: randomTag) { packet.append(contentsOf: $0) }
        packet.append(contentsOf: [UInt8](repeating: 0xff, count: 12))
        packet.append(contentsOf: [0xfe, 0xff, 0xff, 0xff])
        packet.append(contentsOf: [0, 0, 0, 0, 0, 0, 0, 123])
        var address = target.address
        _ = withUnsafePointer(to: &address) { pointer in
            pointer.withMemoryRebound(to: sockaddr.self, capacity: 1) { sockaddrPointer in
                sendto(fd, packet, packet.count, 0, sockaddrPointer, socklen_t(MemoryLayout<sockaddr_in>.size))
            }
        }
    }
    let deadline = Date().addingTimeInterval(max(0.0, timeout))
    var buffer = [UInt8](repeating: 0, count: 2048)
    while true {
        let remaining = deadline.timeIntervalSinceNow
        if remaining <= 0.0 {
            return false
        }
        var pollDescriptor = pollfd(fd: fd, events: Int16(POLLIN), revents: 0)
        let ready = poll(&pollDescriptor, 1, Int32(remaining * 1000.0) + 1)
        if ready < 0 {
            if errno == EINTR {
                continue
            }
            return false
        }
        if ready == 0 {
            return false
        }
        var from = sockaddr_in()
        var fromLength = socklen_t(MemoryLayout<sockaddr_in>.size)
        let count = withUnsafeMutablePointer(to: &from) { pointer in
            pointer.withMemoryRebound(to: sockaddr.self, capacity: 1) { sockaddrPointer in
                recvfrom(fd, &buffer, buffer.count, 0, sockaddrPointer, &fromLength)
            }
        }
        if count < 0 {
            if errno == EINTR || errno == EAGAIN {
                continue
            }
            return false
        }
        if count < 16 {
            continue
        }
        for target in targets where target.address.sin_addr.s_addr == from.sin_addr.s_addr && target.address.sin_port == from.sin_port {
            if Array(buffer[0 ..< 12]) == target.tag {
                return true
            }
        }
    }
}

/// "a.b.c.d:port" → sockaddr_in; nil for anything else (IPv6, names, a bad port).
func telenokIPv4SocketAddress(_ destination: String) -> sockaddr_in? {
    guard let colon = destination.lastIndex(of: ":"), let port = UInt16(destination[destination.index(after: colon)...]), port != 0 else {
        return nil
    }
    var address = sockaddr_in()
    address.sin_len = UInt8(MemoryLayout<sockaddr_in>.size)
    address.sin_family = sa_family_t(AF_INET)
    address.sin_port = port.bigEndian
    let host = String(destination[..<colon])
    guard host.withCString({ inet_pton(AF_INET, $0, &address.sin_addr) }) == 1 else {
        return nil
    }
    return address
}

/// The calls relay's local TURN endpoint and its WebSocket for one call.
///
/// The Rust endpoint (third-party/telenok-relay) binds one 127.0.0.1 UDP port per Telegram TURN server;
/// the engine is given those ports as TURN servers with Telegram's own credentials, so TURN itself still
/// ends at Telegram. Every datagram becomes a frame on one WebSocket to our relay, which sends it on to
/// Telegram over UDP. The WebSocket is `URLSessionWebSocketTask`: TLS is iOS's own (OD-279).
public final class TelenokCallRelayTunnel {
    /// Frames waiting for the WebSocket (before the grant arrives) or sent and not yet written: the
    /// relay's own bound, ~2.5 s of voice. DATA over it is dropped, never queued: a TCP stall must not
    /// become seconds of audio delay.
    static let queueLimit = 128
    static let maxReconnects = 3
    /// A socket that stayed open this long before it closed starts the reconnect count again.
    static let stableSeconds: TimeInterval = 30.0

    /// The engine's side: Telegram's "ip:port" → the local port that stands for it.
    public let localPorts: [String: UInt16]

    private let queue = DispatchQueue(label: "telenok.calls.relay")
    private let log: (String) -> Void
    private let transport: Transport
    private var endpoint: OpaquePointer?
    private var transportRef: Unmanaged<Transport>?

    public init?(destinations: [String], log: @escaping (String) -> Void) {
        self.log = log
        let transport = Transport(log: log)
        let ref = Unmanaged.passRetained(transport)
        let endpoint = destinations.joined(separator: ",").withCString { dests in
            telenok_relay_endpoint_start(dests, { ctx, frame, length, droppable in
                guard let ctx, let frame else {
                    return
                }
                Unmanaged<Transport>.fromOpaque(ctx).takeUnretainedValue().send(Data(bytes: frame, count: length), droppable: droppable)
            }, ref.toOpaque())
        }
        guard let endpoint else {
            ref.release()
            log("relay: local endpoint did not start")
            return nil
        }
        var ports: [String: UInt16] = [:]
        for (index, destination) in destinations.enumerated() {
            let port = telenok_relay_endpoint_local_port(endpoint, index)
            if port != 0 {
                ports[destination] = port
            }
        }
        self.localPorts = ports
        self.transport = transport
        self.transportRef = ref
        self.endpoint = endpoint
        transport.receive = { [weak self] data in
            self?.queue.async {
                guard let self, let endpoint = self.endpoint else {
                    return
                }
                data.withUnsafeBytes { buffer in
                    telenok_relay_endpoint_receive(endpoint, buffer.bindMemory(to: UInt8.self).baseAddress, buffer.count)
                }
            }
        }
        transport.reconnected = { [weak self] in
            self?.queue.async {
                guard let self, let endpoint = self.endpoint else {
                    return
                }
                telenok_relay_endpoint_reset(endpoint)
            }
        }
        log("relay: local endpoint \(destinations.count) server(s)")
    }

    deinit {
        self.stop()
    }

    /// Opens the WebSocket; frames the engine sent before are delivered first. `regrant` asks for a new grant when a
    /// reconnect needs one (the token is past its `exp`, about 10 minutes, or the relay answered 401); without it, or
    /// when it answers nil, the tunnel gives up as before.
    public func connect(grant: TelenokCallRelayGrant, regrant: ((@escaping (TelenokCallRelayGrant?) -> Void) -> Void)? = nil) {
        self.transport.regrant = regrant
        self.transport.connect(grant: grant)
    }

    /// Closes the WebSocket and the local ports. Idempotent; returns at once.
    public func stop() {
        let transport = self.transport
        let log = self.log
        self.queue.async { [endpoint = self.endpoint, transportRef = self.transportRef] in
            guard let endpoint else {
                return
            }
            var up: UInt64 = 0
            var down: UInt64 = 0
            telenok_relay_endpoint_stats(endpoint, &up, &down)
            // Blocks until the endpoint's threads end: the send callback is not called afterwards,
            // so the transport can go.
            telenok_relay_endpoint_stop(endpoint)
            transport.close()
            transportRef?.release()
            log("relay: stopped, datagrams up \(up) down \(down), dropped \(transport.dropped)")
        }
        self.endpoint = nil
        self.transportRef = nil
    }
}

/// The WebSocket side. `send` is called from the endpoint's threads; everything else under `lock`.
@objc(Gedevaba) private final class Transport: NSObject, URLSessionWebSocketDelegate {
    var receive: ((Data) -> Void)?
    var reconnected: (() -> Void)?
    var regrant: ((@escaping (TelenokCallRelayGrant?) -> Void) -> Void)?

    private let log: (String) -> Void
    private let lock = NSLock()
    private var session: URLSession?
    private var task: URLSessionWebSocketTask?
    private var grant: TelenokCallRelayGrant?
    private var pending: [(Data, Bool)] = []
    private var inFlight = 0
    private var reconnects = 0
    /// When the current socket opened (nil: not yet).
    private var openedAt: Date?
    private var isClosed = false
    private(set) var dropped = 0

    init(log: @escaping (String) -> Void) {
        self.log = log
        super.init()
    }

    func connect(grant: TelenokCallRelayGrant) {
        self.lock.lock()
        guard !self.isClosed, self.grant == nil else {
            self.lock.unlock()
            return
        }
        self.grant = grant
        self.lock.unlock()
        self.open()
    }

    private func open() {
        self.lock.lock()
        guard !self.isClosed, let grant = self.grant else {
            self.lock.unlock()
            return
        }
        let configuration = URLSessionConfiguration.ephemeral
        configuration.waitsForConnectivity = false
        configuration.timeoutIntervalForRequest = 10.0
        configuration.httpCookieStorage = nil
        configuration.urlCache = nil
        let session = URLSession(configuration: configuration, delegate: self, delegateQueue: nil)
        var request = URLRequest(url: grant.url)
        request.setValue("Bearer \(grant.token)", forHTTPHeaderField: "Authorization")
        let task = session.webSocketTask(with: request)
        task.maximumMessageSize = 64 * 1024
        let previous = self.session
        self.session = session
        self.task = task
        self.openedAt = nil
        self.inFlight = 0
        let pending = self.pending
        self.pending = []
        self.lock.unlock()

        previous?.invalidateAndCancel()
        task.resume()
        // URLSessionWebSocketTask keeps messages sent before the handshake until it completes.
        for (data, _) in pending {
            self.write(data, task: task)
        }
        self.receiveNext(task: task)
    }

    func send(_ data: Data, droppable: Bool) {
        self.lock.lock()
        if self.isClosed {
            self.lock.unlock()
            return
        }
        guard let task = self.task else {
            if self.pending.count < TelenokCallRelayTunnel.queueLimit || !droppable {
                self.pending.append((data, droppable))
            } else {
                self.dropped += 1
            }
            self.lock.unlock()
            return
        }
        if droppable && self.inFlight >= TelenokCallRelayTunnel.queueLimit {
            self.dropped += 1
            self.lock.unlock()
            return
        }
        self.inFlight += 1
        self.lock.unlock()
        self.write(data, task: task)
    }

    private func write(_ data: Data, task: URLSessionWebSocketTask) {
        task.send(.data(data), completionHandler: { [weak self] _ in
            guard let self else {
                return
            }
            self.lock.lock()
            if self.task === task && self.inFlight > 0 {
                self.inFlight -= 1
            }
            self.lock.unlock()
        })
    }

    private func receiveNext(task: URLSessionWebSocketTask) {
        task.receive(completionHandler: { [weak self] result in
            guard let self else {
                return
            }
            switch result {
            case let .success(message):
                if case let .data(data) = message {
                    self.receive?(data)
                }
                self.receiveNext(task: task)
            case let .failure(error):
                self.failed(task: task, error: error)
            }
        })
    }

    private func failed(task: URLSessionWebSocketTask, error: Error) {
        self.lock.lock()
        guard !self.isClosed, self.task === task else {
            self.lock.unlock()
            return
        }
        let status = (task.response as? HTTPURLResponse)?.statusCode ?? 0
        let now = Date()
        if let openedAt = self.openedAt, now.timeIntervalSince(openedAt) >= TelenokCallRelayTunnel.stableSeconds {
            // A socket that carried the call for a while: this is a new drop, not the same one failing again.
            self.reconnects = 0
        }
        self.task = nil
        self.openedAt = nil
        self.reconnects += 1
        let attempt = self.reconnects
        // 401, or a token past its `exp` (the relay checks it only when a socket opens, about 10 minutes): the same
        // token would fail the same way, so the reconnect goes with a new grant, or not at all.
        let needsGrant = status == 401 || !(self.grant?.opens(at: now) ?? true)
        let regrant = needsGrant ? self.regrant : nil
        let retry = attempt <= TelenokCallRelayTunnel.maxReconnects && (!needsGrant || regrant != nil)
        self.lock.unlock()
        self.log("relay: websocket closed (\(status == 0 ? (error as NSError).domain + " \((error as NSError).code)" : "HTTP \(status)")), \(retry ? "reconnect \(attempt)\(needsGrant ? " with a new token" : "")" : "giving up")")
        guard retry else {
            return
        }
        DispatchQueue.global(qos: .userInitiated).asyncAfter(deadline: .now() + 0.5 * Double(attempt), execute: { [weak self] in
            guard let self else {
                return
            }
            guard let regrant else {
                self.reconnected?()
                self.open()
                return
            }
            regrant({ [weak self] grant in
                guard let self else {
                    return
                }
                guard let grant else {
                    self.log("relay: no new token, giving up")
                    return
                }
                self.lock.lock()
                let isClosed = self.isClosed
                if !isClosed {
                    self.grant = grant
                }
                self.lock.unlock()
                if isClosed {
                    return
                }
                self.reconnected?()
                self.open()
            })
        })
    }

    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask, didOpenWithProtocol protocol: String?) {
        self.lock.lock()
        if self.task === webSocketTask {
            self.openedAt = Date()
        }
        self.lock.unlock()
        self.log("relay: websocket open")
    }

    func close() {
        self.lock.lock()
        self.isClosed = true
        let task = self.task
        let session = self.session
        self.task = nil
        self.session = nil
        self.pending = []
        self.lock.unlock()
        task?.cancel(with: .normalClosure, reason: nil)
        session?.finishTasksAndInvalidate()
    }
}
