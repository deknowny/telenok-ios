import Foundation
import Security
import CryptoKit

/// Wraps and unwraps a small secret (the 48-byte device database key material, OD-364) with a device-bound key.
///
/// On a real device the wrapping key is a non-exportable `SecureEnclave.P256.KeyAgreement` key kept in the
/// keychain under the app's shared access group with `kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`, so the app
/// and its extensions (notification service, share, widget) read the same key after the first unlock, and a copy of
/// the files on another device cannot unwrap them. On the simulator there is no Secure Enclave, so a software
/// symmetric key in the keychain stands in (`#if targetEnvironment(simulator)`).
public protocol TlkKeyEnvelope {
    func wrap(_ plaintext: Data) throws -> Data
    func unwrap(_ ciphertext: Data) throws -> Data
}

public enum TlkKeyEnvelopeError: Error {
    case sealFailed
    case ciphertextTooShort
    case secureEnclaveUnavailable
    case keyCreationFailed(OSStatus)
}

/// HKDF salt binding the derived AES key to Telenok's device-key purpose. A fixed constant: it is not a secret, it
/// only separates this derivation from any other use of the same shared secret.
private let tlkEnvelopeHkdfSalt = Data("Telenok/DeviceKeyWrap/v1".utf8)

/// A P256 key-agreement private key that can play the recipient of an ECIES wrap. Both the software key (simulator,
/// host tests) and the Secure Enclave key (device) conform, so the ECIES core below is shared and host-testable.
protocol TlkAgreementPrivateKey {
    var agreementPublicKeyRaw: Data { get }
    func makeSharedSecret(with publicKey: P256.KeyAgreement.PublicKey) throws -> SharedSecret
}

extension P256.KeyAgreement.PrivateKey: TlkAgreementPrivateKey {
    var agreementPublicKeyRaw: Data { return self.publicKey.rawRepresentation }
    func makeSharedSecret(with publicKey: P256.KeyAgreement.PublicKey) throws -> SharedSecret {
        return try self.sharedSecretFromKeyAgreement(with: publicKey)
    }
}

extension SecureEnclave.P256.KeyAgreement.PrivateKey: TlkAgreementPrivateKey {
    var agreementPublicKeyRaw: Data { return self.publicKey.rawRepresentation }
    func makeSharedSecret(with publicKey: P256.KeyAgreement.PublicKey) throws -> SharedSecret {
        return try self.sharedSecretFromKeyAgreement(with: publicKey)
    }
}

/// A P256 public key's `rawRepresentation` is a fixed 64 bytes (X || Y); the wrapped blob carries it as a prefix.
private let tlkEciesPublicKeyRawLength = 64

/// ECIES over a static recipient key: generate an ephemeral sender key, agree with the recipient's public half,
/// derive an AES key by HKDF-SHA256 and seal the plaintext with AES-GCM. The blob is `ephemeralPublic(64) || sealed`.
struct TlkEciesEnvelope: TlkKeyEnvelope {
    let key: TlkAgreementPrivateKey

    func wrap(_ plaintext: Data) throws -> Data {
        let recipientPublic = try P256.KeyAgreement.PublicKey(rawRepresentation: self.key.agreementPublicKeyRaw)
        let ephemeral = P256.KeyAgreement.PrivateKey()
        let ephemeralPublicRaw = ephemeral.publicKey.rawRepresentation
        let shared = try ephemeral.sharedSecretFromKeyAgreement(with: recipientPublic)
        let symmetricKey = shared.hkdfDerivedSymmetricKey(using: SHA256.self, salt: tlkEnvelopeHkdfSalt, sharedInfo: ephemeralPublicRaw, outputByteCount: 32)
        let sealed = try AES.GCM.seal(plaintext, using: symmetricKey)
        guard let combined = sealed.combined else {
            throw TlkKeyEnvelopeError.sealFailed
        }
        // Build via append so the blob is always zero-indexed; CryptoKit's `rawRepresentation` is a slice whose
        // `startIndex` is not 0, and a concatenation would carry that offset into the stored file.
        var blob = Data()
        blob.append(ephemeralPublicRaw)
        blob.append(combined)
        return blob
    }

    func unwrap(_ ciphertext: Data) throws -> Data {
        guard ciphertext.count > tlkEciesPublicKeyRawLength else {
            throw TlkKeyEnvelopeError.ciphertextTooShort
        }
        // Index relative to `startIndex`: `ciphertext` may be a slice (non-zero `startIndex`).
        let start = ciphertext.startIndex
        let ephemeralPublicRaw = ciphertext.subdata(in: start ..< start + tlkEciesPublicKeyRawLength)
        let sealedData = ciphertext.subdata(in: (start + tlkEciesPublicKeyRawLength) ..< ciphertext.endIndex)
        let ephemeralPublic = try P256.KeyAgreement.PublicKey(rawRepresentation: ephemeralPublicRaw)
        let shared = try self.key.makeSharedSecret(with: ephemeralPublic)
        let symmetricKey = shared.hkdfDerivedSymmetricKey(using: SHA256.self, salt: tlkEnvelopeHkdfSalt, sharedInfo: ephemeralPublicRaw, outputByteCount: 32)
        let box = try AES.GCM.SealedBox(combined: sealedData)
        return try AES.GCM.open(box, using: symmetricKey)
    }
}

/// AES-GCM under a stored symmetric key: the simulator fallback, where there is no Secure Enclave. The blob is the
/// AES-GCM `combined` form (nonce || ciphertext || tag).
struct TlkSymmetricEnvelope: TlkKeyEnvelope {
    let key: SymmetricKey

    func wrap(_ plaintext: Data) throws -> Data {
        let sealed = try AES.GCM.seal(plaintext, using: self.key)
        guard let combined = sealed.combined else {
            throw TlkKeyEnvelopeError.sealFailed
        }
        return combined
    }

    func unwrap(_ ciphertext: Data) throws -> Data {
        let box = try AES.GCM.SealedBox(combined: ciphertext)
        return try AES.GCM.open(box, using: self.key)
    }
}

// MARK: - Keychain storage of the wrapping key

/// The keychain accounts under which the device-key wrapping key lives, shared by the app and its extensions.
/// Secure Enclave blob and the simulator/fallback software key use SEPARATE accounts, so a device that once fell
/// back to a software key and later gets a working Enclave never reads one as the other (a mismatch would make the
/// wrapping key unreproducible and corrupt the database).
private let tlkSecureEnclaveKeyAccount = "me.telenok.deviceKeyWrap.se.v1"
private let tlkSoftwareKeyAccount = "me.telenok.deviceKeyWrap.sw.v1"

private func tlkWrapKeyQuery(account: String, accessGroup: String?) -> [String: Any] {
    var query: [String: Any] = [
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrService as String: account,
        kSecAttrAccount as String: account
    ]
    if let accessGroup = accessGroup, !accessGroup.isEmpty {
        query[kSecAttrAccessGroup as String] = accessGroup
    }
    return query
}

private func tlkLoadWrapKeyData(account: String, accessGroup: String?) -> Data? {
    var query = tlkWrapKeyQuery(account: account, accessGroup: accessGroup)
    query[kSecReturnData as String] = true
    query[kSecMatchLimit as String] = kSecMatchLimitOne
    var result: CFTypeRef?
    let status = SecItemCopyMatching(query as CFDictionary, &result)
    if status != errSecSuccess {
        if status != errSecItemNotFound {
            // Status only; never the key bytes (OD-060).
            NSLog("[TlkDeviceKey] keychain read failed for %@: OSStatus %d", account, Int(status))
        }
        return nil
    }
    guard let data = result as? Data else {
        return nil
    }
    return data
}

/// Stores the wrapping key WRITE-ONCE and returns the `SecItemAdd` status. There is no delete first: an existing
/// item must never be overwritten (that is how two concurrent starters would clobber each other's key). The caller
/// treats `errSecDuplicateItem` as "a sibling won the create" and re-reads the stored key. Non-duplicate failures
/// are logged (status code only, never the key bytes, OD-060).
private func tlkStoreWrapKeyData(_ data: Data, account: String, accessGroup: String?) -> OSStatus {
    var query = tlkWrapKeyQuery(account: account, accessGroup: accessGroup)
    query[kSecValueData as String] = data
    // After first unlock, this device only: extensions reach the key once the device is unlocked once after boot,
    // and the item never leaves this device (no backup, no transfer).
    query[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
    let status = SecItemAdd(query as CFDictionary, nil)
    if status != errSecSuccess && status != errSecDuplicateItem {
        NSLog("[TlkDeviceKey] keychain write failed for %@: OSStatus %d", account, Int(status))
    }
    return status
}

/// Whether a wrapping-key item exists, even if it is momentarily inaccessible (locked before first unlock reports
/// `errSecInteractionNotAllowed`, not `errSecItemNotFound`). Used to decide whether a `.tempkey` that will not
/// unwrap is unrecoverable (no item) or merely temporarily unreadable (item present) — the latter must not clobber.
private func tlkWrapKeyExists(account: String, accessGroup: String?) -> Bool {
    var query = tlkWrapKeyQuery(account: account, accessGroup: accessGroup)
    query[kSecMatchLimit as String] = kSecMatchLimitOne
    let status = SecItemCopyMatching(query as CFDictionary, nil)
    return status == errSecSuccess || status == errSecInteractionNotAllowed
}

/// True if any wrapping-key item (Secure Enclave or software) is present for this access group.
public func tlkDeviceWrappingKeyExists(accessGroup: String?) -> Bool {
    #if targetEnvironment(simulator)
    return tlkWrapKeyExists(account: tlkSoftwareKeyAccount, accessGroup: accessGroup)
    #else
    return tlkWrapKeyExists(account: tlkSecureEnclaveKeyAccount, accessGroup: accessGroup)
        || tlkWrapKeyExists(account: tlkSoftwareKeyAccount, accessGroup: accessGroup)
    #endif
}

/// True if a wrapping key (Secure Enclave blob or software key) is READ from the keychain now — not merely present
/// but locked (errSecInteractionNotAllowed). A read key that does not unwrap `.tempkey` is the wrong key for good.
public func tlkDeviceWrappingKeyReadable(accessGroup: String?) -> Bool {
    #if targetEnvironment(simulator)
    return tlkLoadWrapKeyData(account: tlkSoftwareKeyAccount, accessGroup: accessGroup) != nil
    #else
    return tlkLoadWrapKeyData(account: tlkSecureEnclaveKeyAccount, accessGroup: accessGroup) != nil
        || tlkLoadWrapKeyData(account: tlkSoftwareKeyAccount, accessGroup: accessGroup) != nil
    #endif
}

/// The envelope that production code uses: the Secure Enclave key on a device, a software symmetric key on the
/// simulator. Loaded or created write-once in the keychain under the shared `accessGroup`.
public func tlkDeviceKeyEnvelope(accessGroup: String?) -> TlkKeyEnvelope {
    #if targetEnvironment(simulator)
    return tlkSoftwareFallbackEnvelope(accessGroup: accessGroup)
    #else
    return tlkLoadOrCreateSecureEnclaveEnvelope(accessGroup: accessGroup)
    #endif
}

/// A software symmetric key in the keychain, loaded or created write-once. The simulator path, and the device
/// fallback if the Enclave is genuinely unavailable.
private func tlkSoftwareFallbackEnvelope(accessGroup: String?) -> TlkKeyEnvelope {
    if let data = tlkLoadWrapKeyData(account: tlkSoftwareKeyAccount, accessGroup: accessGroup), data.count == 32 {
        return TlkSymmetricEnvelope(key: SymmetricKey(data: data))
    }
    let candidate = SymmetricKey(size: .bits256)
    let raw = candidate.withUnsafeBytes { Data($0) }
    let status = tlkStoreWrapKeyData(raw, account: tlkSoftwareKeyAccount, accessGroup: accessGroup)
    if status == errSecDuplicateItem,
       let data = tlkLoadWrapKeyData(account: tlkSoftwareKeyAccount, accessGroup: accessGroup), data.count == 32 {
        // A sibling created it first: use theirs, never overwrite.
        return TlkSymmetricEnvelope(key: SymmetricKey(data: data))
    }
    return TlkSymmetricEnvelope(key: candidate)
}

#if !targetEnvironment(simulator)
private func tlkLoadOrCreateSecureEnclaveEnvelope(accessGroup: String?) -> TlkKeyEnvelope {
    if let data = tlkLoadWrapKeyData(account: tlkSecureEnclaveKeyAccount, accessGroup: accessGroup),
       let key = try? SecureEnclave.P256.KeyAgreement.PrivateKey(dataRepresentation: data) {
        return TlkEciesEnvelope(key: key)
    }
    if let candidate = tlkCreateSecureEnclaveKey() {
        let status = tlkStoreWrapKeyData(candidate.dataRepresentation, account: tlkSecureEnclaveKeyAccount, accessGroup: accessGroup)
        if status == errSecSuccess {
            return TlkEciesEnvelope(key: candidate)
        }
        if status == errSecDuplicateItem,
           let data = tlkLoadWrapKeyData(account: tlkSecureEnclaveKeyAccount, accessGroup: accessGroup),
           let key = try? SecureEnclave.P256.KeyAgreement.PrivateKey(dataRepresentation: data) {
            // A sibling won the write-once create: use theirs, never overwrite.
            return TlkEciesEnvelope(key: key)
        }
    }
    // The store failed, or the item is momentarily unreadable: retry the read briefly before giving up, so a
    // transient miss does not drop to the software fallback (which would mismatch an already-wrapped `.tempkey`).
    for _ in 0 ..< 3 {
        usleep(30 * 1000)
        if let data = tlkLoadWrapKeyData(account: tlkSecureEnclaveKeyAccount, accessGroup: accessGroup),
           let key = try? SecureEnclave.P256.KeyAgreement.PrivateKey(dataRepresentation: data) {
            return TlkEciesEnvelope(key: key)
        }
    }
    // Secure Enclave genuinely unavailable (not expected on a device that reported it available): fall back to a
    // device-bound software key under its own account.
    NSLog("[TlkDeviceKey] Secure Enclave unavailable or key creation failed; using software key fallback")
    return tlkSoftwareFallbackEnvelope(accessGroup: accessGroup)
}

private func tlkCreateSecureEnclaveKey() -> SecureEnclave.P256.KeyAgreement.PrivateKey? {
    guard SecureEnclave.isAvailable else {
        return nil
    }
    var accessError: Unmanaged<CFError>?
    guard let access = SecAccessControlCreateWithFlags(nil, kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly, [.privateKeyUsage], &accessError) else {
        return nil
    }
    return try? SecureEnclave.P256.KeyAgreement.PrivateKey(accessControl: access)
}
#endif
