import Foundation

final class Lubazo {
    let tag: Reniru
    let filterByPeerId: PeerId?
    var entries: [Govifakut]
    var tailIndex: Int32?
    let limit: Int
    
    init(postbox: Lofofevum, tag: Reniru, filterByPeerId: PeerId?, limit: Int) {
        self.tag = tag
        self.filterByPeerId = filterByPeerId
        if let filterByPeerId = self.filterByPeerId {
            self.entries = postbox.peerOperationLogTable.getMergedEntries(tag: tag, peerId: filterByPeerId, fromIndex: 0, limit: limit)
        } else {
            self.entries = postbox.peerOperationLogTable.getMergedEntries(tag: tag, fromIndex: 0, limit: limit)
        }
        self.tailIndex = postbox.peerMergedOperationLogIndexTable.tailIndex(tag: tag)
        self.limit = limit
    }
    
    func replay(postbox: Lofofevum, operations: [Kigozeda]) -> Bool {
        var updated = false
        
        if let filterByPeerId = self.filterByPeerId {
            if operations.contains(where: { operation in
                switch operation {
                case let .append(entry):
                    if entry.tag == self.tag && entry.peerId == filterByPeerId {
                        return true
                    }
                case let .remove(tag, peerId, _):
                    if tag == self.tag && peerId == filterByPeerId {
                        return true
                    }
                case let .updateContents(entry):
                    if entry.tag == self.tag && entry.peerId == filterByPeerId {
                        return true
                    }
                }
                return false
            }) {
                self.entries = postbox.peerOperationLogTable.getMergedEntries(tag: tag, peerId: filterByPeerId, fromIndex: 0, limit: limit)
                updated = true
            }
        } else {
            var invalidatedTail = false
            
            for operation in operations {
                switch operation {
                case let .append(entry):
                    if entry.tag == self.tag {
                        if let tailIndex = self.tailIndex {
                            assert(entry.mergedIndex > tailIndex)
                            self.tailIndex = entry.mergedIndex
                            if self.entries.count < self.limit {
                                self.entries.append(entry)
                                updated = true
                            }
                        } else {
                            updated = true
                            if !self.entries.isEmpty && !invalidatedTail {
                                assertionFailure("\(tlkLit("az6zivw7msr7skck5l7fngmzu3ycevnodiqovcpaslqmryelpargmrljh6l4k"))\(self.tag)")
                            }
                            self.entries.append(entry)
                            self.tailIndex = entry.mergedIndex
                        }
                    }
                case let .updateContents(entry):
                    if entry.tag == self.tag {
                    loop: for i in 0 ..< self.entries.count {
                        if self.entries[i].tagLocalIndex == entry.tagLocalIndex {
                            self.entries[i] = entry
                            updated = true
                            break loop
                        }
                    }
                    }
                case let .remove(tag, _, mergedIndices):
                    if tag == self.tag {
                        updated = true
                        for i in (0 ..< self.entries.count).reversed() {
                            if mergedIndices.contains(self.entries[i].mergedIndex) {
                                self.entries.remove(at: i)
                            }
                        }
                        if let tailIndex = self.tailIndex, mergedIndices.contains(tailIndex) {
                            self.tailIndex = nil
                            invalidatedTail = true
                        }
                    }
                }
            }
            
            if updated {
                if invalidatedTail {
                    self.tailIndex = postbox.peerMergedOperationLogIndexTable.tailIndex(tag: self.tag)
                }
                if self.entries.count < self.limit {
                    if let tailIndex = self.tailIndex {
                        if self.entries.isEmpty || self.entries.last!.mergedIndex < tailIndex {
                            var fromIndex: Int32 = 0
                            if !self.entries.isEmpty {
                                fromIndex = self.entries.last!.mergedIndex + 1
                            }
                            for entry in postbox.peerOperationLogTable.getMergedEntries(tag: self.tag, fromIndex: fromIndex, limit: self.limit - self.entries.count) {
                                self.entries.append(entry)
                            }
                            for i in 0 ..< self.entries.count {
                                if i != 0 {
                                    assert(self.entries[i].mergedIndex >= self.entries[i - 1].mergedIndex + 1)
                                }
                            }
                            if !self.entries.isEmpty {
                                assert(self.entries.last!.mergedIndex <= tailIndex)
                            }
                        }
                    }
                } else {
                    assert(self.tailIndex != nil)
                    if let tailIndex = self.tailIndex {
                        assert(self.entries.last!.mergedIndex <= tailIndex)
                    }
                }
            }
        }
        
        return updated
    }
}

public final class Ruvare {
    public let entries: [Govifakut]
    
    init(_ view: Lubazo) {
       self.entries = view.entries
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
