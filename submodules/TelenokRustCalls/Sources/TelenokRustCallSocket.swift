import Foundation
import Darwin
import TelenokRustCallsCore

/// The call's UDP sockets: one per local address (Wi-Fi, cellular; IPv4 and IPv6), each bound to
/// that address, so every datagram is known to have come in at a host candidate (str0m matches the
/// destination against its local candidates). Reads run on `queue`.
final class TelenokRustCallSocket {
    struct Bound {
        let fd: Int32
        let ip: String
        let port: UInt16
        let isIPv6: Bool
        let source: DispatchSourceRead
    }

    private let queue: DispatchQueue
    private var sockets: [Bound] = []
    private(set) var bytesSent: Int64 = 0
    private(set) var bytesReceived: Int64 = 0

    /// (source ip, source port, local ip, local port, data), on `queue`.
    var onDatagram: ((String, UInt16, String, UInt16, Data) -> Void)?

    init(queue: DispatchQueue) {
        self.queue = queue
    }

    deinit {
        self.close()
    }

    /// Opens a socket on each address; returns the bound ones (the host candidates).
    func open(_ interfaces: [TelenokRustCallAddresses.Interface]) -> [(ip: String, port: UInt16)] {
        var result: [(ip: String, port: UInt16)] = []
        for item in interfaces {
            guard let bound = self.bind(ip: item.address, isIPv6: item.isIPv6) else {
                continue
            }
            self.sockets.append(bound)
            result.append((bound.ip, bound.port))
        }
        return result
    }

    func close() {
        for socket in self.sockets {
            socket.source.cancel()
        }
        self.sockets.removeAll()
    }

    func send(fromIP: String, fromPort: UInt16, toIP: String, toPort: UInt16, data: Data) {
        guard let socket = self.sockets.first(where: { $0.ip == fromIP && $0.port == fromPort }) ?? self.sockets.first(where: { $0.isIPv6 == toIP.contains(":") }) else {
            return
        }
        guard var storage = TelenokRustCallSocket.sockaddr(ip: toIP, port: toPort) else {
            return
        }
        let length = socklen_t(storage.ss_family == sa_family_t(AF_INET6) ? MemoryLayout<sockaddr_in6>.size : MemoryLayout<sockaddr_in>.size)
        let sent = data.withUnsafeBytes { buffer -> Int in
            return withUnsafePointer(to: &storage) { pointer in
                pointer.withMemoryRebound(to: Darwin.sockaddr.self, capacity: 1) { address in
                    Darwin.sendto(socket.fd, buffer.baseAddress, buffer.count, 0, address, length)
                }
            }
        }
        if sent > 0 {
            self.bytesSent += Int64(sent)
        }
    }

    private func bind(ip: String, isIPv6: Bool) -> Bound? {
        let fd = Darwin.socket(isIPv6 ? AF_INET6 : AF_INET, SOCK_DGRAM, IPPROTO_UDP)
        guard fd >= 0 else {
            return nil
        }
        let flags = fcntl(fd, F_GETFL, 0)
        _ = fcntl(fd, F_SETFL, flags | O_NONBLOCK)
        guard var storage = TelenokRustCallSocket.sockaddr(ip: ip, port: 0) else {
            Darwin.close(fd)
            return nil
        }
        let length = socklen_t(isIPv6 ? MemoryLayout<sockaddr_in6>.size : MemoryLayout<sockaddr_in>.size)
        let bound = withUnsafePointer(to: &storage) { pointer in
            pointer.withMemoryRebound(to: Darwin.sockaddr.self, capacity: 1) { Darwin.bind(fd, $0, length) }
        }
        guard bound == 0 else {
            Darwin.close(fd)
            return nil
        }
        var local = sockaddr_storage()
        var localLength = socklen_t(MemoryLayout<sockaddr_storage>.size)
        let named = withUnsafeMutablePointer(to: &local) { pointer in
            pointer.withMemoryRebound(to: Darwin.sockaddr.self, capacity: 1) { getsockname(fd, $0, &localLength) }
        }
        guard named == 0, let (_, port) = TelenokRustCallSocket.address(local) else {
            Darwin.close(fd)
            return nil
        }
        let source = DispatchSource.makeReadSource(fileDescriptor: fd, queue: self.queue)
        source.setEventHandler { [weak self] in
            self?.drain(fd: fd, localIP: ip, localPort: port)
        }
        source.setCancelHandler {
            Darwin.close(fd)
        }
        source.resume()
        return Bound(fd: fd, ip: ip, port: port, isIPv6: isIPv6, source: source)
    }

    private func drain(fd: Int32, localIP: String, localPort: UInt16) {
        var buffer = [UInt8](repeating: 0, count: 2048)
        while true {
            var from = sockaddr_storage()
            var fromLength = socklen_t(MemoryLayout<sockaddr_storage>.size)
            let count = buffer.withUnsafeMutableBytes { raw -> Int in
                return withUnsafeMutablePointer(to: &from) { pointer in
                    pointer.withMemoryRebound(to: Darwin.sockaddr.self, capacity: 1) {
                        Darwin.recvfrom(fd, raw.baseAddress, raw.count, 0, $0, &fromLength)
                    }
                }
            }
            if count <= 0 {
                return
            }
            self.bytesReceived += Int64(count)
            guard let (sourceIP, sourcePort) = TelenokRustCallSocket.address(from) else {
                continue
            }
            self.onDatagram?(sourceIP, sourcePort, localIP, localPort, Data(buffer[0 ..< count]))
        }
    }

    static func sockaddr(ip: String, port: UInt16) -> sockaddr_storage? {
        var storage = sockaddr_storage()
        if ip.contains(":") {
            var address = sockaddr_in6()
            address.sin6_len = UInt8(MemoryLayout<sockaddr_in6>.size)
            address.sin6_family = sa_family_t(AF_INET6)
            address.sin6_port = port.bigEndian
            guard inet_pton(AF_INET6, ip, &address.sin6_addr) == 1 else {
                return nil
            }
            withUnsafeMutablePointer(to: &storage) { pointer in
                pointer.withMemoryRebound(to: sockaddr_in6.self, capacity: 1) { $0.pointee = address }
            }
        } else {
            var address = sockaddr_in()
            address.sin_len = UInt8(MemoryLayout<sockaddr_in>.size)
            address.sin_family = sa_family_t(AF_INET)
            address.sin_port = port.bigEndian
            guard inet_pton(AF_INET, ip, &address.sin_addr) == 1 else {
                return nil
            }
            withUnsafeMutablePointer(to: &storage) { pointer in
                pointer.withMemoryRebound(to: sockaddr_in.self, capacity: 1) { $0.pointee = address }
            }
        }
        return storage
    }

    static func address(_ storage: sockaddr_storage) -> (String, UInt16)? {
        var storage = storage
        var text = [CChar](repeating: 0, count: Int(INET6_ADDRSTRLEN))
        switch Int32(storage.ss_family) {
        case AF_INET:
            return withUnsafePointer(to: &storage) { pointer in
                pointer.withMemoryRebound(to: sockaddr_in.self, capacity: 1) { address -> (String, UInt16)? in
                    var raw = address.pointee.sin_addr
                    guard inet_ntop(AF_INET, &raw, &text, socklen_t(text.count)) != nil else {
                        return nil
                    }
                    return (cString(text), UInt16(bigEndian: address.pointee.sin_port))
                }
            }
        case AF_INET6:
            return withUnsafePointer(to: &storage) { pointer in
                pointer.withMemoryRebound(to: sockaddr_in6.self, capacity: 1) { address -> (String, UInt16)? in
                    var raw = address.pointee.sin6_addr
                    guard inet_ntop(AF_INET6, &raw, &text, socklen_t(text.count)) != nil else {
                        return nil
                    }
                    return (cString(text), UInt16(bigEndian: address.pointee.sin6_port))
                }
            }
        default:
            return nil
        }
    }

    /// The device's addresses (getifaddrs), for TelenokRustCallAddresses.candidates.
    static func systemInterfaces() -> [TelenokRustCallAddresses.Interface] {
        var result: [TelenokRustCallAddresses.Interface] = []
        var first: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&first) == 0, let head = first else {
            return []
        }
        defer {
            freeifaddrs(head)
        }
        var cursor: UnsafeMutablePointer<ifaddrs>? = head
        while let item = cursor {
            defer {
                cursor = item.pointee.ifa_next
            }
            guard let address = item.pointee.ifa_addr else {
                continue
            }
            let family = Int32(address.pointee.sa_family)
            guard family == AF_INET || family == AF_INET6 else {
                continue
            }
            var host = [CChar](repeating: 0, count: Int(NI_MAXHOST))
            let length = socklen_t(family == AF_INET6 ? MemoryLayout<sockaddr_in6>.size : MemoryLayout<sockaddr_in>.size)
            guard getnameinfo(address, length, &host, socklen_t(host.count), nil, 0, NI_NUMERICHOST) == 0 else {
                continue
            }
            var text = cString(host)
            if let percent = text.firstIndex(of: "%") {
                text = String(text[..<percent])
            }
            let flags = Int32(item.pointee.ifa_flags)
            result.append(TelenokRustCallAddresses.Interface(
                name: String(cString: item.pointee.ifa_name),
                address: text,
                isIPv6: family == AF_INET6,
                isUp: flags & IFF_UP != 0,
                isLoopback: flags & IFF_LOOPBACK != 0
            ))
        }
        return result
    }
}

/// A NUL-terminated C string in an array (the pointer form of String(cString:), not the deprecated
/// array one).
func cString(_ array: [CChar]) -> String {
    return array.withUnsafeBufferPointer { buffer in
        guard let base = buffer.baseAddress, buffer.contains(0) else {
            return ""
        }
        return String(cString: base)
    }
}
