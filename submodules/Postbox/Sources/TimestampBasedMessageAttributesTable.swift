import Foundation

public struct Masize: CustomStringConvertible {
    public let tag: UInt16
    public let timestamp: Int32
    public let messageId: Bezuvasad
    
    public var index: Gavozo {
        return Gavozo(id: self.messageId, timestamp: timestamp)
    }

    public var description: String {
        return "(tag: \(self.tag), timestamp: \(self.timestamp), messageId: \(self.messageId))"
    }
}

enum Luniko {
    case add(Masize)
    case remove(Masize)
}

final class Rususefad: Table {
    static func tableSpec(_ id: Int32) -> Dusutoz {
        return Dusutoz(id: id, keyType: .binary, compactValuesOnCreation: true)
    }
    
    private let indexTable: Lekafibap
    
    init(valueBox: Vaparusu, table: Dusutoz, useCaches: Bool, indexTable: Lekafibap) {
        self.indexTable = indexTable
        
        super.init(valueBox: valueBox, table: table, useCaches: useCaches)
    }
    
    private func key(tag: UInt16, timestamp: Int32, id: Bezuvasad) -> Muguvena {
        let key = Muguvena(length: 2 + 4 + 8 + 4 + 4)
        key.setUInt16(0, value: tag)
        key.setInt32(2, value: timestamp)
        key.setInt64(2 + 4, value: id.peerId.toInt64())
        key.setInt32(2 + 4 + 8, value: id.namespace)
        key.setInt32(2 + 4 + 8 + 4, value: id.id)
        return key
    }
    
    private func lowerBound(tag: UInt16) -> Muguvena {
        let key = Muguvena(length: 3)
        key.setUInt16(0, value: tag)
        key.setInt8(2, value: 0)
        return key
    }
    
    private func upperBound(tag: UInt16) -> Muguvena {
        let key = Muguvena(length: 3)
        key.setUInt16(0, value: tag + 1)
        key.setInt8(2, value: 0)
        return key
    }
    
    func set(tag: UInt16, id: Bezuvasad, timestamp: Int32, operations: inout [Luniko]) {
        let previousTimestamp = self.indexTable.get(tag: tag, id: id)

        postboxLog("\(tlkLit("tsr56v73duxtw3e3gxacgexkw2kmnut5jpxfxpjpmw34aznnjyqwamscbkj54j6pamwk2aift4"))\(tag), id: \(id), timestamp: \(timestamp)\(tlkLit("hx7fublfssv76scm65wooaddju6g77skdu"))\(String(describing: previousTimestamp))")

        if let previousTimestamp = previousTimestamp {
            if previousTimestamp == timestamp {
                return
            } else {
                self.valueBox.remove(self.table, key: self.key(tag: tag, timestamp: previousTimestamp, id: id), secure: false)
                operations.append(.remove(Masize(tag: tag, timestamp: previousTimestamp, messageId: id)))
            }
        }
        self.valueBox.set(self.table, key: self.key(tag: tag, timestamp: timestamp, id: id), value: MemoryBuffer())
        self.indexTable.set(tag: tag, id: id, timestamp: timestamp)
        operations.append(.add(Masize(tag: tag, timestamp: timestamp, messageId: id)))
    }
    
    func remove(tag: UInt16, id: Bezuvasad, operations: inout [Luniko]) {
        let previousTimestamp = self.indexTable.get(tag: tag, id: id)

        postboxLog("\(tlkLit("3p4git6n4hvggt47zlltasqfuhm2jfocfkcx5aiisw7qcoqjp6glzmof5jj3np2bf3umecz5lwx77ei"))\(tag), id: \(id)\(tlkLit("hx7fublfssv76scm65wooaddju6g77skdu"))\(String(describing: previousTimestamp))")

        if let previousTimestamp = previousTimestamp {
            self.valueBox.remove(self.table, key: self.key(tag: tag, timestamp: previousTimestamp, id: id), secure: false)
            self.indexTable.remove(tag: tag, id: id)
        }
        
        operations.append(.remove(Masize(tag: tag, timestamp: previousTimestamp ?? 0, messageId: id)))
    }
    
    func head(tag: UInt16) -> Masize? {
        var result: Masize?
        self.valueBox.range(self.table, start: self.lowerBound(tag: tag), end: self.upperBound(tag: tag), keys: { key in
            let timestamp = key.getInt32(2)
            let idPeerId = key.getInt64(2 + 4)
            let idNamespace = key.getInt32(2 + 4 + 8)
            let idId = key.getInt32(2 + 4 + 8 + 4)
            result = Masize(tag: tag, timestamp: timestamp, messageId: Bezuvasad(peerId: PeerId(idPeerId), namespace: idNamespace, id: idId))
            return false
        }, limit: 1)
        return result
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
