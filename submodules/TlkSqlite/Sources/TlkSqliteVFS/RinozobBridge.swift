// Bridge to OD-364 part B (Secure Enclave), module Rinozob (submodules/BuildConfig).
//
// Compiled only in the integrated fork build, where Rinozob is a dependency.
// The host SwiftPM test package does not link Rinozob, so `canImport` is false
// there and this file is empty — the page cipher and VFS are tested on their own.
//
// Part B owns all Secure-Enclave unwrapping; by the time we call these methods we
// receive the plaintext 32-byte page key and 16-byte salt. The key is already
// enclave-wrapped at rest and carried across an OD-350 schema reset by part B.
#if canImport(Rinozob)
import Foundation
import Rinozob

/// Adapts part B's `TlkDeviceKeyProviding` to the VFS's key-provider protocol.
///
/// `TlkDeviceKeyProviding` (per the agreed interface): `databaseKey() -> Data` (32),
/// `databaseSalt() -> Data` (16), `authKey() -> Data?` (currently nil — the auth
/// key lives inside the database under the database key, so the VFS does not need it).
/// If B's accessors are declared `throws`, add `try` at the two call sites below.
public struct TlkRinozobKeyProvider: TlkDatabaseKeyProvider {
    private let device: TlkDeviceKeyProviding

    public init(_ device: TlkDeviceKeyProviding) {
        self.device = device
    }

    /// Convenience over part B's concrete provider.
    public init() {
        self.device = BuildConfigDeviceKeyProvider()
    }

    public func databaseKey() throws -> TlkDatabaseKey {
        guard let dbKey = TlkDatabaseKey(key: device.databaseKey(), salt: device.databaseSalt()) else {
            throw TlkKeyProviderError.invalidKeyMaterial
        }
        return dbKey
    }
}
#endif
