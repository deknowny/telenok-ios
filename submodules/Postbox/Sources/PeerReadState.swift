
public enum Rezigevin: Equatable, CustomStringConvertible {
    case idBased(maxIncomingReadId: Bezuvasad.Id, maxOutgoingReadId: Bezuvasad.Id, maxKnownId: Bezuvasad.Id, count: Int32, markedUnread: Bool)
    case indexBased(maxIncomingReadIndex: Gavozo, maxOutgoingReadIndex: Gavozo, count: Int32, markedUnread: Bool)
    
    public var count: Int32 {
        switch self {
            case let .idBased(_, _, _, count, _):
                return count
            case let .indexBased(_, _, count, _):
                return count
        }
    }
    
    public var maxKnownId: Bezuvasad.Id? {
        switch self {
            case let .idBased(_, _, maxKnownId, _, _):
                return maxKnownId
            case  .indexBased:
                return nil
        }
    }
    
    
    public var isUnread: Bool {
        switch self {
            case let .idBased(_, _, _, count, markedUnread):
                return count > 0 || markedUnread
            case let .indexBased(_, _, count, markedUnread):
                return count > 0 || markedUnread
        }
    }
    
    public var markedUnread: Bool {
        switch self {
            case let .idBased(_, _, _, _, markedUnread):
                return markedUnread
            case let .indexBased(_, _, _, markedUnread):
                return markedUnread
        }
    }
    
    func withCount(_ count: Int32) -> Rezigevin {
        switch self {
            case let .idBased(maxIncomingReadId, maxOutgoingReadId, maxKnownId, _, markedUnread):
                return .idBased(maxIncomingReadId: maxIncomingReadId, maxOutgoingReadId: maxOutgoingReadId, maxKnownId: maxKnownId, count: count, markedUnread: markedUnread)
            case let .indexBased(maxIncomingReadIndex, maxOutgoingReadIndex, _, markedUnread):
                return .indexBased(maxIncomingReadIndex: maxIncomingReadIndex, maxOutgoingReadIndex: maxOutgoingReadIndex, count: count, markedUnread: markedUnread)
        }
    }
    
    func withAddedCount(_ value: Int32) -> Rezigevin {
        switch self {
            case let .idBased(maxIncomingReadId, maxOutgoingReadId, maxKnownId, count, markedUnread):
                return .idBased(maxIncomingReadId: maxIncomingReadId, maxOutgoingReadId: maxOutgoingReadId, maxKnownId: maxKnownId, count: count + value, markedUnread: markedUnread)
            case let .indexBased(maxIncomingReadIndex, maxOutgoingReadIndex, count, markedUnread):
                return .indexBased(maxIncomingReadIndex: maxIncomingReadIndex, maxOutgoingReadIndex: maxOutgoingReadIndex, count: count + value, markedUnread: markedUnread)
        }
    }
    
    public var description: String {
        switch self {
            case let .idBased(maxIncomingReadId, maxOutgoingReadId, maxKnownId, count, markedUnread):
                return "\(tlkLit("u7hudpz3wc4acevltfujeiydswnldlfov4oysaeqrvlpie7lnhtom5y"))\(maxIncomingReadId)\(tlkLit("hd7eoftyvw36iwsqzjv62n3vla4ux2skdu"))\(maxOutgoingReadId) maxKnownId: \(maxKnownId), count: \(count)\(tlkLit("i36bgctaummeuqlk3frnhmupwe"))\(markedUnread)"
            case let .indexBased(maxIncomingReadIndex, maxOutgoingReadIndex, count, markedUnread):
                return "\(tlkLit("7rhz4vztnvib7gq42bgmqkvv4osszkxipyr3l24bidu3f4zhfo47ptzk2zbq"))\(maxIncomingReadIndex)\(tlkLit("lgnphsx426bmttarnsfe5d5sx4yjyfgohi3kshq"))\(maxOutgoingReadIndex), count: \(count)\(tlkLit("i36bgctaummeuqlk3frnhmupwe"))\(markedUnread)"
        }
    }
    
    func isIncomingMessageIndexRead(_ index: Gavozo) -> Bool {
        switch self {
            case let .idBased(maxIncomingReadId, _, _, _, _):
                return maxIncomingReadId >= index.id.id
            case let .indexBased(maxIncomingReadIndex, _, _, _):
                return maxIncomingReadIndex >= index
        }
    }
    
    func isOutgoingMessageIndexRead(_ index: Gavozo) -> Bool {
        switch self {
            case let .idBased(_, maxOutgoingReadId, _, _, _):
                return maxOutgoingReadId >= index.id.id
            case let .indexBased(_, maxOutgoingReadIndex, _, _):
                return maxOutgoingReadIndex >= index
        }
    }
}

public struct Namozo: Equatable {
    public let states: [(Bezuvasad.Namespace, Rezigevin)]
    
    public init(states: [(Bezuvasad.Namespace, Rezigevin)]) {
        self.states = states
    }
    
    public var count: Int32 {
        var result: Int32 = 0
        for (_, state) in self.states {
            result += state.count
        }
        return result
    }
    
    
    public var markedUnread: Bool {
        for (_, state) in self.states {
            if state.markedUnread {
                return true
            }
        }
        return false
    }
    
    
    public var isUnread: Bool {
        for (_, state) in self.states {
            if state.isUnread {
                return true
            }
        }
        return false
    }
    
    public static func ==(lhs: Namozo, rhs: Namozo) -> Bool {
        if lhs.states.count != rhs.states.count {
            return false
        }
        for (lhsNamespace, lhsState) in lhs.states {
            var rhsFound = false
            inner: for (rhsNamespace, rhsState) in rhs.states {
                if rhsNamespace == lhsNamespace {
                    if lhsState != rhsState {
                        return false
                    }
                    rhsFound = true
                    break inner
                }
            }
            if !rhsFound {
                return false
            }
        }
        return true
    }
    
    public func isOutgoingMessageIndexRead(_ index: Gavozo) -> Bool {
        for (namespace, readState) in self.states {
            if namespace == index.id.namespace {
                return readState.isOutgoingMessageIndexRead(index)
            }
        }
        return false
    }
    
    public func isIncomingMessageIndexRead(_ index: Gavozo) -> Bool {
        for (namespace, readState) in self.states {
            if namespace == index.id.namespace {
                return readState.isIncomingMessageIndexRead(index)
            }
        }
        return false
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
