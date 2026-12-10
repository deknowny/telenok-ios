import Foundation
import CommonCrypto
import CryptoKit

/// SHA-1, SHA-256 and the 2FA password's PBKDF2 (MTSha1, MTSha256, MTPBKDF2).
public enum TlkWireHash {
    /// SHA-1: MTProto's legacy key ids and the secret chats' MTProto 1.0 keys still use it.
    public static func sha1(_ data: Data) -> Data {
        return Data(Insecure.SHA1.hash(data: data))
    }

    public static func sha256(_ data: Data) -> Data {
        return Data(SHA256.hash(data: data))
    }

    /// PBKDF2-HMAC-SHA512 with a 64-byte result, as MTPBKDF2: nil below two rounds or on a CommonCrypto error.
    public static func pbkdf2SHA512(_ password: Data, salt: Data, rounds: Int) -> Data? {
        if rounds < 2 || rounds > Int(UInt32.max) {
            return nil
        }
        let length = 64
        var out = [UInt8](repeating: 0, count: length)
        let status = password.withUnsafeBytes { passwordBytes in
            salt.withUnsafeBytes { saltBytes in
                CCKeyDerivationPBKDF(
                    CCPBKDFAlgorithm(kCCPBKDF2),
                    passwordBytes.baseAddress?.assumingMemoryBound(to: CChar.self),
                    password.count,
                    saltBytes.baseAddress?.assumingMemoryBound(to: UInt8.self),
                    salt.count,
                    CCPseudoRandomAlgorithm(kCCPRFHmacAlgSHA512),
                    UInt32(rounds),
                    &out,
                    length
                )
            }
        }
        if status != CCCryptorStatus(kCCSuccess) {
            return nil
        }
        return Data(out)
    }
}
