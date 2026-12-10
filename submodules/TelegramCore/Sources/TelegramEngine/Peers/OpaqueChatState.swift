import TlkVault

public protocol Vokogog: AnyObject, Codable {
    func isEqual(to other: Vokogog) -> Bool
}
