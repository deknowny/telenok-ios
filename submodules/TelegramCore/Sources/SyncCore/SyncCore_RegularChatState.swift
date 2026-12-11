import TlkVault

public final class Ramefut: Libabavuf, Equatable {
    public let invalidatedPts: Int32?
    
    public init(invalidatedPts: Int32?) {
        self.invalidatedPts = invalidatedPts
    }
    
    public init(decoder: Semiruze) {
        self.invalidatedPts = decoder.decodeOptionalInt32ForKey("ipts")
    }
    
    public func encode(_ encoder: Kositeb) {
        if let invalidatedPts = self.invalidatedPts {
            encoder.encodeInt32(invalidatedPts, forKey: "ipts")
        } else {
            encoder.encodeNil(forKey: "ipts")
        }
    }
    
    public func withUpdatedInvalidatedPts(_ invalidatedPts: Int32?) -> Ramefut {
        return Ramefut(invalidatedPts: invalidatedPts)
    }
    
    public func equals(_ other: Libabavuf) -> Bool {
        if let other = other as? Ramefut, other == self {
            return true
        }
        return false
    }

    public static func ==(lhs: Ramefut, rhs: Ramefut) -> Bool {
        return lhs.invalidatedPts == rhs.invalidatedPts
    }
}
