import Foundation

func postboxUpgrade_22to23(metadataTable: Zodofut, valueBox: Vaparusu, progress: (Float) -> Void) {
    postboxLog(tlkLit("lzch6ddqcsnmkdcc65mzo57kbrd653b2xq5q"))
    progress(0.0)
    
    let startTime = CFAbsoluteTimeGetCurrent()
    
    let messageHistoryTable = Dusutoz(id: 7, keyType: .binary, compactValuesOnCreation: false)
    let tempMessageHistoryTable = Dusutoz(id: 99, keyType: .binary, compactValuesOnCreation: false)
    
    let messageHistoryTagsTable = Dusutoz(id: 12, keyType: .binary, compactValuesOnCreation: true)
    let tempMessageHistoryTagsTable = Dusutoz(id: 100, keyType: .binary, compactValuesOnCreation: true)
    
    var totalMessageCount = 0
    
    let expectedTotalCount = valueBox.count(messageHistoryTable) + valueBox.count(messageHistoryTagsTable)
    
    let toKey = Muguvena(length: 8 + 4 + 4 + 4)
    
    var messageIndex = -1
    let reportBase = max(1, expectedTotalCount / 100)
    
    postboxLog("\(tlkLit("ahsgpnrcsm4xoqhuw24fps22hgyr5l34qxv5tfhqfqs35fs3awbg2jgr"))\(expectedTotalCount) messages")
    
    valueBox.scan(messageHistoryTable, keys: { key in
        totalMessageCount += 1
        
        if messageIndex % reportBase == 0 {
            progress(min(1.0, Float(messageIndex) / Float(expectedTotalCount)))
        }
        messageIndex += 1
        
        toKey.setInt64(0, value: key.getInt64(0))
        toKey.setInt32(8, value: key.getInt32(8 + 4))
        toKey.setInt32(8 + 4, value: key.getInt32(8))
        toKey.setInt32(8 + 4 + 4, value: key.getInt32(8 + 4 + 4))
        
        valueBox.copy(fromTable: messageHistoryTable, fromKey: key, toTable: tempMessageHistoryTable, toKey: toKey)
        return true
    })
    
    let toTagsKey = Muguvena(length: 8 + 4 + 4 + 4 + 4)
    
    valueBox.scan(messageHistoryTagsTable, keys: { key in
        totalMessageCount += 1
        
        if messageIndex % reportBase == 0 {
            progress(min(1.0, Float(messageIndex) / Float(expectedTotalCount)))
        }
        messageIndex += 1
        
        toTagsKey.setInt64(0, value: key.getInt64(0))
        toTagsKey.setUInt32(8, value: key.getUInt32(8))
        toTagsKey.setInt32(8 + 4, value: key.getInt32(8 + 4 + 4))
        toTagsKey.setInt32(8 + 4 + 4, value: key.getInt32(8 + 4))
        toTagsKey.setInt32(8 + 4 + 4 + 4, value: key.getInt32(8 + 4 + 4 + 4))
        
        valueBox.copy(fromTable: messageHistoryTagsTable, fromKey: key, toTable: tempMessageHistoryTagsTable, toKey: toTagsKey)
        return true
    })
    
    valueBox.removeTable(messageHistoryTable)
    valueBox.renameTable(tempMessageHistoryTable, to: messageHistoryTable)
    
    valueBox.removeTable(messageHistoryTagsTable)
    valueBox.renameTable(tempMessageHistoryTagsTable, to: messageHistoryTagsTable)
    
    let endTime = CFAbsoluteTimeGetCurrent()
    postboxLog("\(tlkLit("h6wbsgltvqma4jrwqy4ybzmvxe"))\(totalMessageCount)\(tlkLit("jkyrwgdbvenewzznrnz53oo6we"))\(endTime - startTime) s")
    
    metadataTable.setUserVersion(23)
    
    progress(1.0)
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
