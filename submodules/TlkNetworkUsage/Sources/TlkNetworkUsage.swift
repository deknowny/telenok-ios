import Foundation
import Darwin

/// Which network the bytes went over: the counters keep cellular and everything else apart.
public enum TlkNetworkUsageInterface: Sendable {
    case cellular
    case other
}

/// Where one traffic category is counted: the stats file and the four counter slots (cellular/other ×
/// incoming/outgoing) of the category. In place of MtProtoKit's MTNetworkUsageCalculationInfo (OD-342, plan 1.1).
public struct TlkNetworkUsageInfo: Equatable, Sendable {
    public let filePath: String
    public let incomingCellularKey: Int32
    public let outgoingCellularKey: Int32
    public let incomingOtherKey: Int32
    public let outgoingOtherKey: Int32

    public init(filePath: String, incomingCellularKey: Int32, outgoingCellularKey: Int32, incomingOtherKey: Int32, outgoingOtherKey: Int32) {
        self.filePath = filePath
        self.incomingCellularKey = incomingCellularKey
        self.outgoingCellularKey = outgoingCellularKey
        self.incomingOtherKey = incomingOtherKey
        self.outgoingOtherKey = outgoingOtherKey
    }

    func key(interface: TlkNetworkUsageInterface, incoming: Bool) -> Int32 {
        switch interface {
        case .cellular:
            return incoming ? self.incomingCellularKey : self.outgoingCellularKey
        case .other:
            return incoming ? self.incomingOtherKey : self.outgoingOtherKey
        }
    }
}

/// The stats file: slot `key` is a native-endian Int64 at byte offset `key * 8` (the layout MtProtoKit's
/// MTNetworkUsageManager wrote, so existing counters stay). A slot past the end of the file reads as 0.
/// Not thread-safe by itself: `TlkNetworkUsageManager` calls it on its queue only.
public enum TlkNetworkUsageFile {
    /// Adds `deltas` (key → bytes) to the stored slots.
    public static func add(path: String, deltas: [Int32: Int64]) {
        if deltas.isEmpty {
            return
        }
        guard let handle = self.open(path: path) else {
            return
        }
        defer {
            close(handle)
        }
        for (key, delta) in deltas.sorted(by: { $0.key < $1.key }) {
            let current = self.read(handle: handle, key: key)
            self.write(handle: handle, key: key, value: current &+ delta)
        }
    }

    /// Zeroes `reset` and then stores `set` (key → value) as is.
    public static func reset(path: String, reset: [Int32], set: [Int32: Int64]) {
        guard let handle = self.open(path: path) else {
            return
        }
        defer {
            close(handle)
        }
        for key in reset {
            self.write(handle: handle, key: key, value: 0)
        }
        for (key, value) in set.sorted(by: { $0.key < $1.key }) {
            self.write(handle: handle, key: key, value: value)
        }
    }

    /// The stored value of every key (0 for a slot never written).
    public static func read(path: String, keys: [Int32]) -> [Int32: Int64] {
        var result: [Int32: Int64] = [:]
        for key in keys {
            result[key] = 0
        }
        guard let handle = self.open(path: path) else {
            return result
        }
        defer {
            close(handle)
        }
        for key in keys {
            result[key] = self.read(handle: handle, key: key)
        }
        return result
    }

    private static func open(path: String) -> Int32? {
        let handle = Darwin.open(path, O_RDWR | O_CREAT, S_IRUSR | S_IWUSR)
        return handle >= 0 ? handle : nil
    }

    private static func read(handle: Int32, key: Int32) -> Int64 {
        if key < 0 {
            return 0
        }
        var value: Int64 = 0
        let count = withUnsafeMutableBytes(of: &value) { buffer -> Int in
            return pread(handle, buffer.baseAddress, 8, off_t(key) * 8)
        }
        return count == 8 ? value : 0
    }

    private static func write(handle: Int32, key: Int32, value: Int64) {
        if key < 0 {
            return
        }
        var value = value
        let _ = withUnsafeBytes(of: &value) { buffer -> Int in
            return pwrite(handle, buffer.baseAddress, 8, off_t(key) * 8)
        }
    }
}

/// Counts the traffic of one session (or one update) into the stats file. Bytes are summed in memory and
/// written at most once a second and when the manager goes, as MtProtoKit's MTNetworkUsageManager did.
/// Thread-safe: every call hops onto the manager's own queue.
public final class TlkNetworkUsageManager: @unchecked Sendable {
    /// How long added bytes wait in memory before the file is written.
    public static let syncDelay: TimeInterval = 1.0

    public let info: TlkNetworkUsageInfo
    private let queue: DispatchQueue
    private var pending: [Int32: Int64] = [:]
    private var syncScheduled = false

    public init(info: TlkNetworkUsageInfo) {
        self.info = info
        self.queue = DispatchQueue(label: "me.telenok.network-usage")
    }

    deinit {
        let path = self.info.filePath
        let pending = self.pending
        if !pending.isEmpty {
            TlkNetworkUsageFile.add(path: path, deltas: pending)
        }
    }

    public func addIncomingBytes(_ bytes: Int, interface: TlkNetworkUsageInterface) {
        self.add(bytes, key: self.info.key(interface: interface, incoming: true))
    }

    public func addOutgoingBytes(_ bytes: Int, interface: TlkNetworkUsageInterface) {
        self.add(bytes, key: self.info.key(interface: interface, incoming: false))
    }

    /// Writes what is pending, then zeroes `keys` and stores `setKeys`; `completion` runs on the manager's queue.
    public func reset(keys: [Int32], setKeys: [Int32: Int64], completion: (@Sendable () -> Void)? = nil) {
        self.queue.async {
            self.syncLocked()
            TlkNetworkUsageFile.reset(path: self.info.filePath, reset: keys, set: setKeys)
            completion?()
        }
    }

    /// Writes what is pending and reads `keys` (0 for a slot never written); `completion` runs on the manager's queue.
    public func currentStats(keys: [Int32], completion: @escaping @Sendable ([Int32: Int64]) -> Void) {
        self.queue.async {
            self.syncLocked()
            completion(TlkNetworkUsageFile.read(path: self.info.filePath, keys: keys))
        }
    }

    /// Writes what is pending now and waits for it (tests and shutdown).
    public func flush() {
        self.queue.sync {
            self.syncLocked()
        }
    }

    private func add(_ bytes: Int, key: Int32) {
        if bytes <= 0 {
            return
        }
        let delta = Int64(clamping: bytes)
        self.queue.async { [self] in
            self.pending[key, default: 0] &+= delta
            if !self.syncScheduled {
                self.syncScheduled = true
                self.queue.asyncAfter(deadline: .now() + TlkNetworkUsageManager.syncDelay) { [weak weakSelf = self] in
                    weakSelf?.syncLocked()
                }
            }
        }
    }

    private func syncLocked() {
        self.syncScheduled = false
        let pending = self.pending
        self.pending.removeAll()
        TlkNetworkUsageFile.add(path: self.info.filePath, deltas: pending)
    }
}
