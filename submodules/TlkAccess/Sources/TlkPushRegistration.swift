import Foundation

/// Registering this device for pushes on the new core: the account's push key (kept in the keyring the
/// notification extension reads, made once and then reused, as the old app kept it in Postbox) goes to the server
/// with the APNs or VoIP token (`account.registerDevice`), so the pushes come encrypted with it.
public enum TlkPushRegistration {
    public static let apnsTokenType: Int32 = 1
    public static let voipTokenType: Int32 = 9

    /// The account's key from the keyring, or a new one stored there.
    public static func key(for account: Int64, keyring: TlkPushKeyring) throws -> TlkPushKey {
        if let entry = try keyring.entries().first(where: { $0.account == account }) {
            return entry.key
        }
        let key = TlkPushKey.generate()
        try keyring.store(key, account: account)
        return key
    }

    /// Registers `token` (hex, as APNs gives it to the app) for `account`; `otherAccounts` are the other accounts
    /// signed in on this device (the server then does not send their pushes twice). Returns the key used.
    @discardableResult
    public static func register(token: Data, tokenType: Int32, sandbox: Bool, account: Int64, otherAccounts: [Int64], keyring: TlkPushKeyring, transport: any TlkAuthTransport) async throws -> TlkPushKey {
        let key = try TlkPushRegistration.key(for: account, keyring: keyring)
        let reply = try await transport.send(.registerDevice(tokenType: tokenType, token: TlkPushRegistration.hex(token), sandbox: sandbox, secret: key.secret, otherUIDs: otherAccounts.filter { $0 != account }), dc: nil)
        guard reply == .done else {
            throw TlkRPCError(code: 400, message: "account.registerDevice: refused")
        }
        return key
    }

    /// Stops pushes for `token` (sign-out); the key leaves the keyring.
    public static func unregister(token: Data, tokenType: Int32, account: Int64, otherAccounts: [Int64], keyring: TlkPushKeyring, transport: any TlkAuthTransport) async throws {
        _ = try await transport.send(.unregisterDevice(tokenType: tokenType, token: TlkPushRegistration.hex(token), otherUIDs: otherAccounts.filter { $0 != account }), dc: nil)
        try keyring.forget(account: account)
    }

    static func hex(_ data: Data) -> String {
        return data.map { String(format: "%02x", $0) }.joined()
    }
}
