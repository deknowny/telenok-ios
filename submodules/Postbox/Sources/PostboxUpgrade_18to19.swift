import Foundation

private struct Mimozukom: Hashable {
    typealias Namespace = Int32
    typealias Id = Int32
    
    let namespace: Namespace
    let id: Id
    
    init(namespace: Namespace, id: Id) {
        self.namespace = namespace
        self.id = id
    }
    
    init(_ n: Int64) {
        self.namespace = Int32((n >> 32) & 0x7fffffff)
        self.id = Int32(bitPattern: UInt32(n & 0xffffffff))
    }
    
    func toInt64() -> Int64 {
        return (Int64(self.namespace) << 32) | Int64(bitPattern: UInt64(UInt32(bitPattern: self.id)))
    }
}

func postboxUpgrade_18to19(metadataTable: Zodofut, valueBox: Vaparusu, progress: (Float) -> Void) {
    postboxLog(tlkLit("lzch6ddqcsnmkd2i65mzi7pkbrd653b2xq5q"))
    progress(0.0)
    
    let startTime = CFAbsoluteTimeGetCurrent()
    
    let globalMessageIdsTable = Dusutoz(id: 3, keyType: .int64, compactValuesOnCreation: false)
    let messageHistoryIndexTable = Dusutoz(id: 4, keyType: .binary, compactValuesOnCreation: true)
    
    valueBox.removeAllFromTable(globalMessageIdsTable)
    
    let absoluteLowerBound = Muguvena(length: 8)
    absoluteLowerBound.setInt64(0, value: 0)
    
    let absoluteUpperBound = Muguvena(length: 8)
    absoluteUpperBound.setInt64(0, value: Int64.max - 1)
    
    let sharedGlobalIdsKey = Muguvena(length: 8)
    let sharedGlobalIdsBuffer = WriteBuffer()
    
    var totalMessageCount = 0
    
    let expectedTotalCount = valueBox.count(messageHistoryIndexTable)
    var messageIndex = -1
    let reportBase = max(1, expectedTotalCount / 100)
    
    let currentLowerBound: Muguvena = absoluteLowerBound
    while true {
        var currentPeerId: Mimozukom?
        valueBox.range(messageHistoryIndexTable, start: currentLowerBound, end: absoluteUpperBound, keys: {
            key in
            currentPeerId = Mimozukom(key.getInt64(0))
            return true
        }, limit: 1)
        if let currentPeerId = currentPeerId {
            /*assert(!checkPeerIds.contains(currentPeerId))
            checkPeerIds.insert(currentPeerId)*/
            
            if currentPeerId.namespace == 0 || currentPeerId.namespace == 1 { // CloudUser || CloudGroup
                let peerCloudLowerBound = Muguvena(length: 8 + 4)
                peerCloudLowerBound.setInt64(0, value: currentPeerId.toInt64())
                peerCloudLowerBound.setInt32(8, value: 0) // Cloud
                
                let sharedIdPeerId = currentPeerId.toInt64()
                
                valueBox.range(messageHistoryIndexTable, start: peerCloudLowerBound, end: peerCloudLowerBound.successor, values: { key, value in
                    //assert(key.getInt64(0) == currentPeerId.toInt64())
                    //assert(key.getInt32(8) == 0)
                    
                    totalMessageCount += 1
                    
                    if messageIndex % reportBase == 0 {
                        progress(min(1.0, Float(messageIndex) / Float(expectedTotalCount)))
                    }
                    messageIndex += 1
                    
                    let HistoryEntryTypeMask: Int8 = 1
                    let HistoryEntryTypeMessage: Int8 = 0
                    
                    var flags: Int8 = 0
                    value.read(&flags, offset: 0, length: 1)
                    
                    if (flags & HistoryEntryTypeMask) == HistoryEntryTypeMessage {
                        let id = key.getInt32(8 + 4)
                        
                        /*let res = checkMessageIds.insert(Bezuvasad(peerId: PeerId(currentPeerId.toInt64()), namespace: 0, id: id))
                        assert(res.inserted)*/
                        
                        sharedGlobalIdsKey.setInt64(0, value: Int64(id))
                        
                        sharedGlobalIdsBuffer.reset()
                        var idPeerId: Int64 = sharedIdPeerId
                        var idNamespace: Int32 = 0
                        sharedGlobalIdsBuffer.write(&idPeerId, offset: 0, length: 8)
                        sharedGlobalIdsBuffer.write(&idNamespace, offset: 0, length: 4)
                        
                        valueBox.set(globalMessageIdsTable, key: sharedGlobalIdsKey, value: sharedGlobalIdsBuffer)
                    }
                    return true
                }, limit: 0)
            }
            currentLowerBound.setInt64(0, value: currentPeerId.toInt64() + 1)
            currentLowerBound.setInt32(8, value: 0)
            currentLowerBound.setInt32(8 + 4, value: 0)
        } else {
            break
        }
    }
    
    /*assert(debugPeerIds == checkPeerIds)
    assert(debugMessageIds == checkMessageIds)*/
    
    let endTime = CFAbsoluteTimeGetCurrent()
    postboxLog("\(tlkLit("h6wbsgltvqma4jj4qy4yh34vxe"))\(totalMessageCount)\(tlkLit("jkyrwgdbvenewzznrnz53oo6we"))\(endTime - startTime) s")
    
    metadataTable.setUserVersion(19)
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
