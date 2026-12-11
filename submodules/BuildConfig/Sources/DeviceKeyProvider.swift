import Foundation

/// The clean seam other subsystems use to obtain the decrypted device keys, so they depend on this contract rather
/// than on how the keys are stored (OD-364). The SQLite page-encryption VFS (t-telenok-ios-sqlite-vfs) takes the
/// database key and salt through this protocol.
///
/// Today the auth key is kept inside the encrypted database and is therefore protected by `databaseKey()`, so
/// `authKey()` returns `nil`. The wrapping primitive (`TlkKeyEnvelope.wrap/unwrap`) is reusable, so a dedicated
/// wrapped auth-key blob can be added here later without changing callers.
public protocol TlkDeviceKeyProviding {
    /// The 32-byte database (SQLite page) encryption key, unwrapped (Secure Enclave on a device) for this device.
    func databaseKey() -> Data
    /// The 16-byte salt paired with the database key.
    func databaseSalt() -> Data
    /// The decrypted auth key, when it is stored separately from the database; `nil` when it lives inside the
    /// database protected by `databaseKey()` (today's layout).
    func authKey() -> Data?
}

/// The production provider: reads the device key material from `<rootPath>/.tempkey`, unwrapping the Secure Enclave
/// envelope under the shared keychain access group derived from `baseAppBundleId`.
public struct BuildConfigDeviceKeyProvider: TlkDeviceKeyProviding {
    private let parameters: DeviceSpecificEncryptionParameters

    public init(rootPath: String, baseAppBundleId: String) {
        self.parameters = BuildConfig.deviceSpecificEncryptionParameters(rootPath, baseAppBundleId: baseAppBundleId)
    }

    public func databaseKey() -> Data {
        return self.parameters.key
    }

    public func databaseSalt() -> Data {
        return self.parameters.salt
    }

    public func authKey() -> Data? {
        return nil
    }
}
