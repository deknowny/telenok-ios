import Foundation
import Security

/// The database key material the encrypting VFS needs to open a database:
/// a 32-byte page key and a 16-byte salt (matches Postbox's existing
/// `Kovuze` encryption parameters, which OD-350 carries across schema resets).
public struct TlkDatabaseKey {
    public let key: Data   // 32 bytes
    public let salt: Data  // 16 bytes

    public init?(key: Data, salt: Data) {
        guard key.count == 32, salt.count == 16 else { return nil }
        self.key = key
        self.salt = salt
    }
}

/// How the VFS obtains the *decrypted* database key.
///
/// This is the single integration point with OD-364 part B (Secure Enclave):
/// part B's provider unwraps the key material with the Secure Enclave and hands
/// back the plaintext `TlkDatabaseKey`. In the integrated build use
/// `TlkRinozobKeyProvider` (see RinozobBridge.swift), which wraps part B's
/// `TlkDeviceKeyProviding`. `TlkDirectKeyProvider` (an in-memory key) and
/// `TlkKeychainKeyProvider` (a plain Keychain item) remain for host tests and
/// for environments without part B.
///
/// Agreed contract with part B: `databaseKey()` returns the ready-to-use
/// plaintext 32-byte key + 16-byte salt, or throws if the key cannot be
/// produced (device locked, SE unavailable, item missing). The VFS never sees
/// the wrapped/enclave form — unwrapping is entirely B's responsibility.
public protocol TlkDatabaseKeyProvider {
    func databaseKey() throws -> TlkDatabaseKey
}

public enum TlkKeyProviderError: Error {
    case keyUnavailable
    case invalidKeyMaterial
}

/// Temporary stand-in: a key held directly in memory (used by tests and by the
/// current callers until part B's Secure Enclave provider is wired in).
public struct TlkDirectKeyProvider: TlkDatabaseKeyProvider {
    private let value: TlkDatabaseKey
    public init(_ value: TlkDatabaseKey) { self.value = value }
    public func databaseKey() throws -> TlkDatabaseKey { value }
}

/// Temporary fallback: reads the raw key + salt from a plain Keychain item.
///
/// This is deliberately simple; the Secure-Enclave-backed provider from part B
/// replaces it. On the simulator (no Secure Enclave) a software key provider is
/// used instead, per the brief.
public struct TlkKeychainKeyProvider: TlkDatabaseKeyProvider {
    private let service: String
    private let account: String

    public init(service: String, account: String) {
        self.service = service
        self.account = account
    }

    public func databaseKey() throws -> TlkDatabaseKey {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]
        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        guard status == errSecSuccess, let blob = item as? Data else {
            throw TlkKeyProviderError.keyUnavailable
        }
        // Stored blob is key (32) || salt (16).
        guard blob.count == 48 else { throw TlkKeyProviderError.invalidKeyMaterial }
        guard let dbKey = TlkDatabaseKey(key: blob.prefix(32), salt: blob.suffix(16)) else {
            throw TlkKeyProviderError.invalidKeyMaterial
        }
        return dbKey
    }
}
