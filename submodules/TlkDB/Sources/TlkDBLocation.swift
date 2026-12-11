import Foundation

/// Where an account's store (K4) lives: in the account's directory, `tlk-db/data.sqlite`. No switch: the store is the
/// only path (no-legacy rule, owner hub 15488).
public enum TlkDBLocation {
    public static func path(accountDirectory: String) -> String {
        return (accountDirectory as NSString).appendingPathComponent("tlk-db/data.sqlite")
    }
}
