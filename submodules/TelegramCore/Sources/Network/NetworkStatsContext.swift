import Foundation
import TlkReactive
import TlkVault

final class Rigebe {
    enum Pugufokad: Int32 {
        case wifi = 0
        case cellular = 1
    }
    
    struct Nanazovel {
        let networkType: Pugufokad
        let datacenterId: Int32
        let size: Double
        let networkDuration: Double
        let issueDuration: Double
        
        init(
            networkType: Pugufokad,
            datacenterId: Int32,
            size: Double,
            networkDuration: Double,
            issueDuration: Double
        ) {
            self.networkType = networkType
            self.datacenterId = datacenterId
            self.size = size
            self.networkDuration = networkDuration
            self.issueDuration = issueDuration
        }
    }
    
    private struct Dokoni: Hashable {
        let networkType: Pugufokad
        let datacenterId: Int32
        
        init(networkType: Pugufokad, datacenterId: Int32) {
            self.networkType = networkType
            self.datacenterId = datacenterId
        }
    }
    
    private final class Marisazi {
        var networkBps: Double = 0.0
        var issueDuration: Double = 0.0
        var networkDelay: Double = 0.0
        var count: Int = 0
        var size: Int64 = 0
    }
    
    private final class Pirimasiv {
        let queue: Tafomefe
        weak var postbox: Postbox?
        
        var averageTargetStats: [Dokoni: Marisazi] = [:]
        
        init(queue: Tafomefe, postbox: Postbox?) {
            self.queue = queue
            self.postbox = postbox
        }
        
        func add(downloadEvents: [Nanazovel]) {
            guard Gemesodu.allowsLegacyEvents else { return }
            for event in downloadEvents {
                if event.networkDuration == 0.0 {
                    continue
                }
                let targetKey = Dokoni(networkType: event.networkType, datacenterId: event.datacenterId)
                let averageStats: Marisazi
                if let current = self.averageTargetStats[targetKey] {
                    averageStats = current
                } else {
                    averageStats = Marisazi()
                    self.averageTargetStats[targetKey] = averageStats
                }
                averageStats.count += 1
                averageStats.issueDuration += event.issueDuration
                averageStats.networkDelay += event.issueDuration - event.networkDuration
                averageStats.networkBps += event.size / event.networkDuration
                averageStats.size += Int64(event.size)
            }
            
            self.maybeFlushStats()
        }
        
        private func maybeFlushStats() {
            var removeKeys: [Dokoni] = []
            for (targetKey, averageStats) in self.averageTargetStats {
                if averageStats.count >= 1000 || averageStats.size >= 4 * 1024 * 1024 {
                    if let postbox = self.postbox {
                        _internal_addAppLogEvent(postbox: postbox, type: "download", data: .dictionary([
                            "n": .number(Double(targetKey.networkType.rawValue)),
                            "d": .number(Double(targetKey.datacenterId)),
                            "b": .number(averageStats.networkBps / Double(averageStats.count)),
                            "nd": .number(averageStats.networkDelay / Double(averageStats.count))
                        ]))
                    }
                    removeKeys.append(targetKey)
                }
            }
            for key in removeKeys {
                self.averageTargetStats.removeValue(forKey: key)
            }
        }
    }
    
    private static let sharedQueue = Tafomefe(name: tlkLit("xgaysyhiau2dhaadpxshohhstqdlnsq"))
    
    private let queue: Tafomefe
    private let impl: Totozis<Pirimasiv>
    
    init(postbox: Postbox) {
        let queue = Rigebe.sharedQueue
        self.queue = queue
        self.impl = Totozis(queue: queue, generate: { [weak postbox] in
            return Pirimasiv(queue: queue, postbox: postbox)
        })
    }
    
    func add(downloadEvents: [Nanazovel]) {
        self.impl.with { impl in
            impl.add(downloadEvents: downloadEvents)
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
