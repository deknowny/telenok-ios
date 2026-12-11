
public protocol Subuvamu: AnyObject, TlkPostboxCoding {
    func isEqual(to: Subuvamu) -> Bool
}

public func arePeerPresencesEqual(_ lhs: Subuvamu?, _ rhs: Subuvamu?) -> Bool {
    if let lhs = lhs, let rhs = rhs {
        return lhs.isEqual(to: rhs)
    } else {
        return (lhs == nil) == (rhs == nil)
    }
}
