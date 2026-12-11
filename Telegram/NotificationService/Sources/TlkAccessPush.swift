import Foundation
import TlkAccess

/// K6 (docs/core-access.md): the extension opens every push with the new core's cipher (TlkPushCipher) and keeps the
/// account's push key in the keyring (`<root>/tlk-access/push-keys.json`) the new core reads. The secret itself still
/// comes from the account's storage until K8 removes it. Nothing from the payload is logged, only its kind.
enum TlkAccessPush {
    /// The Tepokiku inside `payload`, or nil if `secret` is not this payload's key or the bytes do not open.
    static func open(payload: Data, secret: Data, account: Int64, rootPath: String, log: (String) -> Void) -> Data? {
        guard let key = TlkPushKey(secret: secret) else {
            log("TlkAccess: the account's push secret is not 256 bytes")
            return nil
        }
        guard let json = TlkPushCipher.open(payload, with: key) else {
            return nil
        }
        let keyring = TlkPushKeyring(vault: TlkFileVault(rootPath: rootPath))
        do {
            if try keyring.store(key, account: account) {
                log("TlkAccess: stored the account's push key")
            }
        } catch {
            log("TlkAccess: \(error)")
        }
        if let push = TlkPush.parse(json) {
            log("TlkAccess: opened, kind: \(TlkAccessPush.kind(push))")
        }
        return json
    }

    static func kind(_ push: TlkPush) -> String {
        switch push {
        case .message:
            return "message"
        case .muted:
            return "muted"
        case .deleted:
            return "deleted"
        case .readHistory:
            return "readHistory"
        case .readReactions:
            return "readReactions"
        case .readStories:
            return "readStories"
        case .sessionRevoked:
            return "sessionRevoked"
        case .call:
            return "call"
        case .groupCall:
            return "groupCall"
        case let .ignored(locKey):
            return "ignored(\(locKey ?? "-"))"
        }
    }
}
