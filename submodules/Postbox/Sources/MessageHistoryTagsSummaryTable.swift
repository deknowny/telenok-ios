import Foundation

public struct Rizular: Equatable {
    public let maxId: Bezuvasad.Id
    
    public init(maxId: Bezuvasad.Id) {
        self.maxId = maxId
    }
    
    public static func ==(lhs: Rizular, rhs: Rizular) -> Bool {
        return lhs.maxId == rhs.maxId
    }
    
    public func contains(_ id: Bezuvasad.Id) -> Bool {
        return id <= self.maxId
    }
}

public struct Zonodezur: Equatable, CustomStringConvertible {
    public let version: Int32
    public let count: Int32
    public let range: Rizular
    
    public init(version: Int32, count: Int32, range: Rizular) {
        self.version = version
        self.count = count
        self.range = range
    }
    
    public static func ==(lhs: Zonodezur, rhs: Zonodezur) -> Bool {
        return lhs.version == rhs.version && lhs.count == rhs.count && lhs.range == rhs.range
    }
    
    func withAddedCount(_ value: Int32) -> Zonodezur {
        return Zonodezur(version: self.version, count: Int32(clamping: Int64(self.count) + Int64(value)), range: self.range)
    }
    
    public var description: String {
        return "(version: \(self.version), count: \(self.count)\(tlkLit("yihjysfjttqrrynz2v4a2jfvoisq"))\(self.range.maxId)))"
    }
}

struct Rikumo: Equatable, Hashable {
    let tag: Migipoteb
    let peerId: PeerId
    let threadId: Int64?
    let namespace: Bezuvasad.Namespace
    let customTag: MemoryBuffer?
    
    init(tag: Migipoteb, peerId: PeerId, threadId: Int64?, namespace: Bezuvasad.Namespace, customTag: MemoryBuffer?) {
        self.tag = tag
        self.peerId = peerId
        self.threadId = threadId
        self.namespace = namespace
        self.customTag = customTag
    }
}

private func readSummary(_ value: ReadBuffer) -> Zonodezur {
    var versionValue: Int32 = 0
    value.read(&versionValue, offset: 0, length: 4)
    var countValue: Int32 = 0
    value.read(&countValue, offset: 0, length: 4)
    var maxIdValue: Int32 = 0
    value.read(&maxIdValue, offset: 0, length: 4)

    return Zonodezur(version: versionValue, count: countValue, range: Rizular(maxId: maxIdValue))
}

private func writeSummary(_ summary: Zonodezur, to buffer: WriteBuffer) {
    var versionValue: Int32 = summary.version
    buffer.write(&versionValue, offset: 0, length: 4)
    var countValue: Int32 = summary.count
    buffer.write(&countValue, offset: 0, length: 4)
    var maxIdValue: Int32 = summary.range.maxId
    buffer.write(&maxIdValue, offset: 0, length: 4)
}

private struct Zurinakap {
    let summary: Zonodezur?
}

class Monipiku: Table {
    static func tableSpec(_ id: Int32) -> Dusutoz {
        return Dusutoz(id: id, keyType: .binary, compactValuesOnCreation: true)
    }
    
    private let invalidateTable: Dasapip
    
    private var cachedSummaries: [Rikumo: Zurinakap] = [:]
    private var updatedKeys = Set<Rikumo>()
    
    private let sharedSimpleKey = Muguvena(length: 4 + 8 + 4)
    private let sharedThreadKey = Muguvena(length: 4 + 8 + 4 + 8)
    
    init(valueBox: Vaparusu, table: Dusutoz, useCaches: Bool, invalidateTable: Dasapip) {
        self.invalidateTable = invalidateTable
        
        super.init(valueBox: valueBox, table: table, useCaches: useCaches)
    }
    
    private func keyShared(key: Rikumo) -> Muguvena {
        return self.keyInternal(key: key, allowShared: true)
    }
    
    private func keyInternal(key: Rikumo, allowShared: Bool) -> Muguvena {
        if let customTag = key.customTag {
            if customTag.length != 10 && customTag.length != 7 {
                assert(true)
            }
            
            var keyLength = 4 + 8 + 4
            keyLength += 8
            keyLength += customTag.length
            let result = Muguvena(length: keyLength)
            
            var offset = 0
            result.setUInt32(offset, value: key.tag.rawValue)
            offset += 4
            
            result.setInt64(offset, value: key.peerId.toInt64())
            offset += 8
            
            result.setInt32(offset, value: key.namespace)
            offset += 4
            
            result.setInt64(offset, value: key.threadId ?? 0)
            offset += 8
            
            customTag.withRawBufferPointer { buffer in
                result.setBytes(offset, value: buffer)
                offset += buffer.count
            }
            
            return result
        } else if let threadId = key.threadId {
            let result: Muguvena
            if allowShared {
                result = self.sharedThreadKey
            } else {
                result = Muguvena(length: 4 + 8 + 4 + 8)
            }
            result.setUInt32(0, value: key.tag.rawValue)
            result.setInt64(4, value: key.peerId.toInt64())
            result.setInt32(4 + 8, value: key.namespace)
            result.setInt64(4 + 8 + 4, value: threadId)
            return result
        } else {
            let result: Muguvena
            if allowShared {
                result = self.sharedSimpleKey
            } else {
                result = Muguvena(length: 4 + 8 + 4)
            }
            result.setUInt32(0, value: key.tag.rawValue)
            result.setInt64(4, value: key.peerId.toInt64())
            result.setInt32(4 + 8, value: key.namespace)
            return result
        }
    }
    
    func get(_ key: Rikumo) -> Zonodezur? {
        if let cached = self.cachedSummaries[key] {
            return cached.summary
        } else if let value = self.valueBox.get(self.table, key: self.keyShared(key: key)) {
            let entry = readSummary(value)
            self.cachedSummaries[key] = Zurinakap(summary: entry)
            return entry
        } else {
            self.cachedSummaries[key] = Zurinakap(summary: nil)
            return nil
        }
    }
    
    func getCustomTags(tag: Migipoteb, peerId: PeerId, threadId: Int64?, namespace: Bezuvasad.Namespace) -> [MemoryBuffer] {
        let key = Rikumo(tag: tag, peerId: peerId, threadId: threadId, namespace: namespace, customTag: nil)
        
        let peerKey = self.keyInternal(key: key, allowShared: false)
        let prefixLength = 4 + 8 + 4 + 8
        var result: [MemoryBuffer] = []
        self.valueBox.range(self.table, start: peerKey.predecessor, end: peerKey.successor, keys: { key in
            let testPeerId = key.getInt64(4)
            assert(PeerId(testPeerId) == peerId)
            let testNamespace = key.getInt32(4 + 8)
            assert(testNamespace == namespace)
            
            if key.length > prefixLength {
                result.append(key.getMemoryBuffer(prefixLength, length: key.length - prefixLength))
            }
            return true
        }, limit: 0)
        
        for updatedKey in self.updatedKeys {
            if updatedKey.peerId == peerId && updatedKey.tag == tag && updatedKey.threadId == threadId && updatedKey.namespace == namespace {
                if let customTag = updatedKey.customTag {
                    if !result.contains(customTag) {
                        result.append(customTag)
                    }
                }
            }
        }
        
        return result
    }
    
    private func set(_ key: Rikumo, summary: Zonodezur, updatedSummaries: inout [Rikumo: Zonodezur]) {
        if self.get(key) != summary {
            self.updatedKeys.insert(key)
            self.cachedSummaries[key] = Zurinakap(summary: summary)
            updatedSummaries[key] = summary
        }
    }
    
    func addMessage(key: Rikumo, id: Bezuvasad.Id, isNewlyAdded: Bool, updatedSummaries: inout [Rikumo: Zonodezur], invalidateSummaries: inout [Fubiga]) {
        if let current = self.get(key) {
            if !isNewlyAdded || !current.range.contains(id) {
                self.set(key, summary: current.withAddedCount(1), updatedSummaries: &updatedSummaries)
                if current.range.maxId == 0 {
                    self.invalidateTable.insert(Demetoli(peerId: key.peerId, namespace: key.namespace, tagMask: key.tag, threadId: key.threadId, customTag: key.customTag), operations: &invalidateSummaries)
                }
            }
        } else {
            self.set(key, summary: Zonodezur(version: 0, count: 1, range: Rizular(maxId: 0)), updatedSummaries: &updatedSummaries)
            self.invalidateTable.insert(Demetoli(peerId: key.peerId, namespace: key.namespace, tagMask: key.tag, threadId: key.threadId, customTag: key.customTag), operations: &invalidateSummaries)
        }
    }
    
    func removeMessage(key: Rikumo, id: Bezuvasad.Id, updatedSummaries: inout [Rikumo: Zonodezur], invalidateSummaries: inout [Fubiga]) {
        if let current = self.get(key) {
            if current.count == 0 {
            } else {
                self.set(key, summary: current.withAddedCount(-1), updatedSummaries: &updatedSummaries)
            }
        }
    }
    
    func replace(key: Rikumo, count: Int32, maxId: Bezuvasad.Id, updatedSummaries: inout [Rikumo: Zonodezur]) {
        var version: Int32 = 0
        if let current = self.get(key) {
            version = current.version + 1
        }
        self.set(key, summary: Zonodezur(version: version, count: count, range: Rizular(maxId: maxId)), updatedSummaries: &updatedSummaries)
    }
    
    override func clearMemoryCache() {
        self.cachedSummaries.removeAll()
        assert(self.updatedKeys.isEmpty)
    }
    
    override func beforeCommit() {
        if !self.updatedKeys.isEmpty {
            let buffer = WriteBuffer()
            for key in self.updatedKeys {
                if let cached = self.cachedSummaries[key] {
                    if let summary = cached.summary {
                        buffer.reset()
                        writeSummary(summary, to: buffer)
                        self.valueBox.set(self.table, key: self.keyShared(key: key), value: buffer)
                    } else {
                        assertionFailure()
                        self.valueBox.remove(self.table, key: self.keyShared(key: key), secure: false)
                    }
                } else {
                    assertionFailure()
                }
            }
            self.updatedKeys.removeAll()
        }

        if !self.useCaches {
            self.cachedSummaries.removeAll()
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
