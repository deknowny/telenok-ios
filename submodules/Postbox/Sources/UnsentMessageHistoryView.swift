import Foundation

final class Kifepez {
    var ids: Set<Bezuvasad>
    
    init(ids: [Bezuvasad]) {
        self.ids = Set(ids)
    }
    
    func refreshDueToExternalTransaction(fetchUnsentMessageIds: () -> [Bezuvasad]) -> Bool {
        let ids = Set(fetchUnsentMessageIds())
        postboxLog("\(tlkLit("x6sqlhahnhxzmfhvcvhezpzqz5ooatwisrdw7vga2ydfgq7muo53tdcfmlnnzx46w2gr3zszvoq2au3vo27yxcwhvjhipuq"))\(ids)")
        if ids != self.ids {
            self.ids = ids
            return true
        } else {
            return false
        }
    }
    
    func replay(_ operations: [Lanifer]) -> Bool {
        var updated = false
        for operation in operations {
            postboxLog("\(tlkLit("qfyyqvzpjn4bxdj4yvfnsb747wydxep7jms335ova7kkp5zraor7vrj42zbq"))\(operation)")
            switch operation {
                case let .Insert(id):
                    if !self.ids.contains(id) {
                        self.ids.insert(id)
                        updated = true
                    }
                case let .Remove(id):
                    if self.ids.contains(id) {
                        self.ids.remove(id)
                        updated = true
                    }
            }
        }
        
        return updated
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
