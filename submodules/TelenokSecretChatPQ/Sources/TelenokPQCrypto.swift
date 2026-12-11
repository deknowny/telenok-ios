import Foundation
import CryptoKit

/// A key encapsulation mechanism. The app uses ML-KEM-768 from CryptoKit (`systemKEM`, iOS 26+); tests also drive
/// the state machine with a fake of the same sizes.
public protocol TelenokKEM {
    /// A new key pair: the private key in its storable form (CryptoKit: the 64-byte seed) and the public key.
    func generate() throws -> (privateKey: Data, publicKey: Data)
    func encapsulate(publicKey: Data) throws -> (sharedSecret: Data, ciphertext: Data)
    func decapsulate(privateKey: Data, ciphertext: Data) throws -> Data
}

@available(iOS 26.0, macOS 26.0, *)
public struct CryptoKitMLKEM768: TelenokKEM {
    public init() {
    }

    public func generate() throws -> (privateKey: Data, publicKey: Data) {
        let key = try MLKEM768.PrivateKey.generate()
        return (key.seedRepresentation, key.publicKey.rawRepresentation)
    }

    public func encapsulate(publicKey: Data) throws -> (sharedSecret: Data, ciphertext: Data) {
        let result = try MLKEM768.PublicKey(rawRepresentation: publicKey).encapsulate()
        return (result.sharedSecret.withUnsafeBytes { Data($0) }, result.encapsulated)
    }

    public func decapsulate(privateKey: Data, ciphertext: Data) throws -> Data {
        let key = try MLKEM768.PrivateKey(seedRepresentation: privateKey, publicKey: nil)
        return try key.decapsulate(ciphertext).withUnsafeBytes { Data($0) }
    }
}

public enum TelenokPQCrypto {
    /// ML-KEM-768 when the OS has it (iOS 26+), nil otherwise: the chat then stays classical.
    public static func systemKEM() -> TelenokKEM? {
        if #available(iOS 26.0, macOS 26.0, *) {
            return CryptoKitMLKEM768()
        }
        return nil
    }

    static let salt = Data("telenok/secret-chat/pq-hybrid".utf8)

    /// The hybrid key of an exchange: HKDF-SHA256 over the 256-byte DH key of the PFS rekey followed by the ML-KEM
    /// shared secret, bound by `info` to the version, the chat, the exchange and both KEM messages. 256 bytes, like the
    /// DH key it replaces, so the chat's AES-IGE/MTProto 2.0 framing is unchanged. It holds as long as either the DH
    /// or ML-KEM part does.
    public static func hybridKey(dhKey: Data, sharedSecret: Data, chatId: Int64, exchangeId: Int64, publicKey: Data, ciphertext: Data) -> Data {
        var info = Data()
        info.append(TelenokPQMessage.magic)
        info.append(TelenokPQMessage.version)
        appendLittleEndian(&info, UInt64(bitPattern: chatId))
        appendLittleEndian(&info, UInt64(bitPattern: exchangeId))
        info.append(Data(SHA256.hash(data: publicKey)))
        info.append(Data(SHA256.hash(data: ciphertext)))
        let derived = HKDF<SHA256>.deriveKey(inputKeyMaterial: SymmetricKey(data: dhKey + sharedSecret), salt: salt, info: info, outputByteCount: 256)
        return derived.withUnsafeBytes { Data($0) }
    }

    /// Telegram's secret chat key fingerprint: the last 8 bytes of SHA1(key), read in the device's (little-endian)
    /// byte order, as `SecretChatRekeySession.swift` computes it.
    public static func keyFingerprint(_ key: Data) -> Int64 {
        let digest = [UInt8](Insecure.SHA1.hash(data: key))
        return Int64(bitPattern: readLittleEndian(digest, at: digest.count - 8, count: 8))
    }
}
