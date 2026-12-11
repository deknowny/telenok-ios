import Foundation
import CryptoKit

/// On-disk per-page format constants for the Telenok encrypting SQLite VFS.
///
/// Every database page is `pageSize` bytes both as SQLite sees it and on disk
/// (no file-size inflation). SQLite is told to leave `reserved` bytes at the end
/// of every page unused (via `SQLITE_FCNTL_RESERVE_BYTES`); we store the per-page
/// AES-GCM nonce and authentication tag there. The leading `pageSize - reserved`
/// bytes hold SQLite's actual page content and are what we encrypt.
public enum TlkPageFormat {
    /// Reserved bytes carved out of every page for our nonce + tag (+ padding).
    public static let reservedBytes = 32
    /// AES-GCM nonce size.
    public static let nonceSize = 12
    /// AES-GCM authentication tag size.
    public static let tagSize = 16
    /// Default SQLite page size we create databases with.
    public static let defaultPageSize = 4096

    // 12 (nonce) + 16 (tag) = 28 <= 32 reserved bytes. The remaining 4 bytes are padding.
}

public enum TlkPageCipherError: Error, Equatable {
    case badPageSize
    case shortPage
    case authenticationFailed
}

/// Encrypts and decrypts individual SQLite database pages with AES-256-GCM.
///
/// The symmetric key is derived with HKDF-SHA256 from the raw database key
/// (handed to us by the key provider / part B) and the database salt, so the
/// stored key material and the AES key are not the same bytes. The page index
/// is bound as additional authenticated data (AAD), so a page copied to another
/// offset fails authentication.
public struct TlkPageCipher {
    /// Full page size, in bytes (content + reserved area). Equal on disk and in memory.
    public let pageSize: Int
    /// Reserved bytes at the tail of each page that hold the nonce + tag.
    public let reserved: Int
    private let key: SymmetricKey

    /// Number of content bytes per page that SQLite actually uses and we encrypt.
    public var payloadSize: Int { pageSize - reserved }

    public init(
        key: Data,
        salt: Data,
        pageSize: Int = TlkPageFormat.defaultPageSize,
        reserved: Int = TlkPageFormat.reservedBytes
    ) {
        precondition(pageSize > reserved + TlkPageFormat.nonceSize + TlkPageFormat.tagSize, file: #fileID)
        precondition(reserved >= TlkPageFormat.nonceSize + TlkPageFormat.tagSize, file: #fileID)
        self.pageSize = pageSize
        self.reserved = reserved
        // Separate the stored DB key from the AES key. Uses both the key and the
        // per-database salt from the login credentials (OD-350 carries these over).
        self.key = HKDF<SHA256>.deriveKey(
            inputKeyMaterial: SymmetricKey(data: key),
            salt: salt,
            info: Data("TlkSqlitePageKey/v1".utf8),
            outputByteCount: 32
        )
    }

    private func aad(pageIndex: UInt64) -> Data {
        var value = pageIndex.littleEndian
        return withUnsafeBytes(of: &value) { Data($0) }
    }

    /// Encrypts one full plaintext page (exactly `pageSize` bytes, SQLite's view)
    /// into one full on-disk page (`pageSize` bytes: ciphertext + nonce + tag).
    public func encrypt(page plaintext: [UInt8], pageIndex: UInt64) throws -> [UInt8] {
        guard plaintext.count == pageSize else { throw TlkPageCipherError.shortPage }
        let payload = Data(plaintext[0..<payloadSize])
        let nonce = AES.GCM.Nonce()
        let sealed = try AES.GCM.seal(payload, using: key, nonce: nonce, authenticating: aad(pageIndex: pageIndex))

        var out = [UInt8](repeating: 0, count: pageSize)
        // Ciphertext is the same length as the payload for GCM.
        out.replaceSubrange(0..<payloadSize, with: sealed.ciphertext)
        // Reserved tail: [nonce (12)][tag (16)][padding (reserved-28)].
        let nonceBytes = Array(nonce)
        out.replaceSubrange(payloadSize..<(payloadSize + TlkPageFormat.nonceSize), with: nonceBytes)
        out.replaceSubrange(
            (payloadSize + TlkPageFormat.nonceSize)..<(payloadSize + TlkPageFormat.nonceSize + TlkPageFormat.tagSize),
            with: sealed.tag
        )
        return out
    }

    /// Decrypts one full on-disk page back into SQLite's plaintext page.
    ///
    /// The reserved tail in the returned page is zeroed — SQLite never reads the
    /// reserved region of a main-database page, so this is safe and avoids leaking
    /// the nonce/tag into SQLite's buffers.
    public func decrypt(page ondisk: [UInt8], pageIndex: UInt64) throws -> [UInt8] {
        guard ondisk.count == pageSize else { throw TlkPageCipherError.shortPage }
        let ciphertext = Data(ondisk[0..<payloadSize])
        let nonceBytes = Data(ondisk[payloadSize..<(payloadSize + TlkPageFormat.nonceSize)])
        let tag = Data(ondisk[(payloadSize + TlkPageFormat.nonceSize)..<(payloadSize + TlkPageFormat.nonceSize + TlkPageFormat.tagSize)])
        do {
            let nonce = try AES.GCM.Nonce(data: nonceBytes)
            let box = try AES.GCM.SealedBox(nonce: nonce, ciphertext: ciphertext, tag: tag)
            let payload = try AES.GCM.open(box, using: key, authenticating: aad(pageIndex: pageIndex))
            var out = [UInt8](repeating: 0, count: pageSize)
            out.replaceSubrange(0..<payloadSize, with: payload)
            return out
        } catch {
            throw TlkPageCipherError.authenticationFailed
        }
    }
}

// MARK: - Field-level value encryption (hub 17407, stage 1)
//
// Replaces the page-level encrypting VFS (tlk-enc) with per-value AES-256-GCM so Postbox opens
// the database on the ordinary system VFS (stock SQLite, like upstream Telegram) and the
// device-only App Group lock IOERRs disappear. A stored value is: byte 0 = format version,
// then CryptoKit's combined box (12-byte nonce + ciphertext + 16-byte tag). The key is the
// 32-byte device database key (Secure Enclave-wrapped at rest). No value plaintext hits disk.

public let tlkValueFormatV1: UInt8 = 1

/// Encrypts a Postbox value blob with the 32-byte device key. A valid 32-byte key never fails.
public func tlkEncryptValue(_ plaintext: Data, key: Data) -> Data {
    let sealed = try! AES.GCM.seal(plaintext, using: SymmetricKey(data: key))
    var out = Data(capacity: plaintext.count + 1 + 28)
    out.append(tlkValueFormatV1)
    out.append(sealed.combined!)
    return out
}

/// Decrypts a stored Postbox value blob. Returns nil (the caller keeps the bytes unchanged)
/// when the version marker is not ours or authentication fails — never crashes, so a stray
/// plaintext or foreign blob cannot bring the app down.
public func tlkDecryptValue(_ stored: Data, key: Data) -> Data? {
    guard let marker = stored.first, marker == tlkValueFormatV1 else {
        return nil
    }
    let body = stored.subdata(in: stored.index(after: stored.startIndex) ..< stored.endIndex)
    guard let box = try? AES.GCM.SealedBox(combined: body),
          let plaintext = try? AES.GCM.open(box, using: SymmetricKey(data: key)) else {
        return nil
    }
    return plaintext
}
