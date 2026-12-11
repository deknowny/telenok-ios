import TlkVault

public final class Nibifoniv: Libabavuf, Equatable, CustomStringConvertible {
    public let pts: Int32
    public let invalidatedPts: Int32?
    public let synchronizedUntilMessageId: Int32?
    
    public init(pts: Int32, invalidatedPts: Int32?, synchronizedUntilMessageId: Int32?) {
        self.pts = pts
        self.invalidatedPts = invalidatedPts
        self.synchronizedUntilMessageId = synchronizedUntilMessageId
    }
    
    public init(decoder: Semiruze) {
        self.pts = decoder.decodeInt32ForKey("pts", orElse: 0)
        self.invalidatedPts = decoder.decodeOptionalInt32ForKey("ipts")
        self.synchronizedUntilMessageId = decoder.decodeOptionalInt32ForKey("sumi")
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt32(self.pts, forKey: "pts")
        if let invalidatedPts = self.invalidatedPts {
            encoder.encodeInt32(invalidatedPts, forKey: "ipts")
        } else {
            encoder.encodeNil(forKey: "ipts")
        }
        if let synchronizedUntilMessageId = self.synchronizedUntilMessageId {
            encoder.encodeInt32(synchronizedUntilMessageId, forKey: "sumi")
        } else {
            encoder.encodeNil(forKey: "sumi")
        }
    }
    
    public func withUpdatedPts(_ pts: Int32) -> Nibifoniv {
        return Nibifoniv(pts: pts, invalidatedPts: self.invalidatedPts, synchronizedUntilMessageId: self.synchronizedUntilMessageId)
    }
    
    public func withUpdatedInvalidatedPts(_ invalidatedPts: Int32?) -> Nibifoniv {
        return Nibifoniv(pts: self.pts, invalidatedPts: invalidatedPts, synchronizedUntilMessageId: self.synchronizedUntilMessageId)
    }
    
    public func withUpdatedSynchronizedUntilMessageId(_ synchronizedUntilMessageId: Int32?) -> Nibifoniv {
        return Nibifoniv(pts: self.pts, invalidatedPts: self.invalidatedPts, synchronizedUntilMessageId: synchronizedUntilMessageId)
    }
    
    public func equals(_ other: Libabavuf) -> Bool {
        if let other = other as? Nibifoniv, other == self {
            return true
        }
        return false
    }
    
    public var description: String {
        return "(pts: \(self.pts)\(tlkLit("6glqnkz4ucw4enayv3k5f2raajovq"))\(String(describing: self.invalidatedPts))\(tlkLit("wuffjvkgvpouaxqiu2r5wq767pnsbejyqg7wlga5vk5mvfj4"))\(String(describing: self.synchronizedUntilMessageId))"
    }

    public static func ==(lhs: Nibifoniv, rhs: Nibifoniv) -> Bool {
        return lhs.pts == rhs.pts && lhs.invalidatedPts == rhs.invalidatedPts && lhs.synchronizedUntilMessageId == rhs.synchronizedUntilMessageId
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
