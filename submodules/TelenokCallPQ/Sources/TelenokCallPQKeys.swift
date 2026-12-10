import Foundation
import CryptoKit

/// The key derivations of the call hybrid (docs/call-pq.md). The DH key is the 256-byte key Telegram's call
/// handshake (`phone.requestCall` / `acceptCall` / `confirmCall`) gives both ends.
public enum TelenokCallPQKeys {
    static let signalSalt = Data("telenok/call/pq-signal".utf8)
    static let hybridSalt = Data("telenok/call/pq-hybrid".utf8)
    static let emojiLabel = Data("telenok/call/pq-emoji".utf8)

    /// The sealing key of one direction of the exchange: bound to the DH key, the call and the direction.
    public static func signalKey(dhKey: Data, callId: Int64, direction: TelenokCallPQFrame.Direction) -> SymmetricKey {
        var info = Data()
        info.append(TelenokCallPQFrame.magic)
        info.append(TelenokCallPQFrame.version)
        appendLittleEndian(&info, UInt64(bitPattern: callId))
        info.append(direction.rawValue)
        return HKDF<SHA256>.deriveKey(inputKeyMaterial: SymmetricKey(data: dhKey), salt: signalSalt, info: info, outputByteCount: 32)
    }

    /// The call's hybrid key: HKDF-SHA256 over the DH key followed by the ML-KEM shared secret, bound to the call and
    /// both KEM messages. 256 bytes, like the DH key it replaces, so every tgcalls version takes it unchanged. It holds
    /// as long as either the DH or the ML-KEM part does.
    public static func hybridKey(dhKey: Data, sharedSecret: Data, callId: Int64, publicKey: Data, ciphertext: Data) -> Data {
        var info = Data()
        info.append(TelenokCallPQFrame.magic)
        info.append(TelenokCallPQFrame.version)
        appendLittleEndian(&info, UInt64(bitPattern: callId))
        info.append(Data(SHA256.hash(data: publicKey)))
        info.append(Data(SHA256.hash(data: ciphertext)))
        let derived = HKDF<SHA256>.deriveKey(inputKeyMaterial: SymmetricKey(data: dhKey + sharedSecret), salt: hybridSalt, info: info, outputByteCount: 256)
        return derived.withUnsafeBytes { Data($0) }
    }

    /// What the call screen needs of the hybrid key, without the key: both ends get the same seed.
    public static func visualSeed(hybridKey: Data) -> Data {
        return Data(SHA256.hash(data: emojiLabel + hybridKey))
    }

    /// The emoji hash of a hybrid call: the seed mixed with Telegram's own (SHA256(DH key ‖ g_a)). Comparing these
    /// emoji in person checks the ML-KEM exchange too, so an attacker who could break the DH part live and swap the
    /// KEM messages still shows up.
    public static func visualHash(seed: Data, classicalVisualHash: Data) -> Data {
        return Data(SHA256.hash(data: seed + classicalVisualHash))
    }
}

func appendLittleEndian<T: FixedWidthInteger>(_ data: inout Data, _ value: T) {
    var little = value.littleEndian
    withUnsafeBytes(of: &little) { data.append(contentsOf: $0) }
}
