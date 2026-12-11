import Foundation
import CryptoKit

/// A short, non-reversible fingerprint of a database key+salt, for diagnostics only.
///
/// The first 8 hex characters of SHA-256(key ‖ salt). It never reveals key material
/// (OD-060): SHA-256 is one-way and only a prefix is kept. Its purpose is to tell,
/// from a log, whether two opens of the same database used the SAME key/salt. A keyed
/// file created under one fingerprint and reopened under a different one is exactly the
/// P0 IOERR (an authorised-account postbox whose device key changed between the open
/// that created it and the open that failed — a fresh-install `.tempkey` that was not
/// persisted, or a different process/key).
public func tlkKeyFingerprint(key: Data, salt: Data) -> String {
    var data = Data()
    data.append(key)
    data.append(salt)
    let digest = SHA256.hash(data: data)
    return digest.prefix(4).map { String(format: "%02x", $0) }.joined()
}
