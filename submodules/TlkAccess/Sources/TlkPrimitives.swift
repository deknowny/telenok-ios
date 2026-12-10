import Foundation
import CommonCrypto
import CryptoKit

/// The system's hashes (CryptoKit), PBKDF2 and the AES block (CommonCrypto). Everything else in the module is built
/// on these four.
enum TlkPrimitives {
    /// Only for the push key id (the low 64 bits of SHA-1 of the secret), as the server computes it.
    static func sha1(_ data: Data) -> Data {
        return Data(Insecure.SHA1.hash(data: data))
    }

    static func sha256(_ data: Data) -> Data {
        return Data(SHA256.hash(data: data))
    }

    /// PBKDF2 with HMAC-SHA512 (the 2FA password hash, `iter100000`).
    static func pbkdf2SHA512(password: Data, salt: Data, iterations: Int, count: Int) -> Data? {
        var out = [UInt8](repeating: 0, count: count)
        let status = password.withUnsafeBytes { passwordBytes in
            salt.withUnsafeBytes { saltBytes in
                CCKeyDerivationPBKDF(
                    CCPBKDFAlgorithm(kCCPBKDF2),
                    passwordBytes.baseAddress?.assumingMemoryBound(to: CChar.self),
                    password.count,
                    saltBytes.baseAddress?.assumingMemoryBound(to: UInt8.self),
                    salt.count,
                    CCPseudoRandomAlgorithm(kCCPRFHmacAlgSHA512),
                    UInt32(iterations),
                    &out,
                    count
                )
            }
        }
        return status == CCCryptorStatus(kCCSuccess) ? Data(out) : nil
    }

    /// One AES-256 block (16 bytes) with a 32-byte key, either way (ECB of a single block).
    static func aes256(key: Data, block: [UInt8], encrypt: Bool) -> [UInt8]? {
        guard key.count == 32, block.count == 16 else {
            return nil
        }
        var out = [UInt8](repeating: 0, count: 16)
        var moved = 0
        let status = key.withUnsafeBytes { keyBytes in
            CCCrypt(
                CCOperation(encrypt ? kCCEncrypt : kCCDecrypt),
                CCAlgorithm(kCCAlgorithmAES),
                CCOptions(kCCOptionECBMode),
                keyBytes.baseAddress,
                32,
                nil,
                block,
                16,
                &out,
                16,
                &moved
            )
        }
        return status == CCCryptorStatus(kCCSuccess) && moved == 16 ? out : nil
    }
}
