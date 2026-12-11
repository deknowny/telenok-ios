import Foundation
import MTHellTde2eFFI

/// Group call E2E on Telegram's tde2e in Rust (garvis mthell-tde2e through `mthell_tde2e.h`):
/// the call blockchain, the group shared key, packet encryption and the emoji fingerprint, wire
/// compatible with Telegram's clients. Blocks from the server go in as they come; blocks made
/// here go to the server as they are.

/// A key in the library's keychain: `keyId` is what `TelegramKeyPair.id` stores.
public final class TelenokTde2eKeyPair {
    public let keyId: Int64
    public let publicKey: Data

    /// nil unless `publicKey` is 32 bytes.
    public init?(keyId: Int64, publicKey: Data) {
        guard publicKey.count == 32 else {
            return nil
        }
        self.keyId = keyId
        self.publicKey = publicKey
    }

    public static func generate() -> TelenokTde2eKeyPair? {
        var keyId: Int64 = 0
        var publicKey = [UInt8](repeating: 0, count: 32)
        guard mthell_tde2e_key_generate(&keyId, &publicKey) == 0 else {
            return nil
        }
        return TelenokTde2eKeyPair(keyId: keyId, publicKey: Data(publicKey))
    }
}

public struct TelenokTde2eParticipant {
    /// Stable for one key: the public key in hex.
    public let internalId: String
    public let userId: Int64
}

private func takeBytes(_ bytes: MthellTde2eBytes) -> Data {
    defer {
        mthell_tde2e_bytes_free(bytes)
    }
    guard let data = bytes.data, bytes.len > 0 else {
        return Data()
    }
    return Data(bytes: data, count: Int(bytes.len))
}

private func emptyBytes() -> MthellTde2eBytes {
    return MthellTde2eBytes(data: nil, len: 0)
}

/// Runs `body` on the bytes of `data` (a null pointer for empty data).
private func withBytes<R>(_ data: Data, _ body: (UnsafePointer<UInt8>?, Int) -> R) -> R {
    return data.withUnsafeBytes { raw in
        return body(raw.bindMemory(to: UInt8.self).baseAddress, raw.count)
    }
}

/// The first block of a new call with us alone.
public func telenokTde2eZeroBlock(keyPair: TelenokTde2eKeyPair, userId: Int64) -> Data? {
    var out = emptyBytes()
    let rc = withBytes(keyPair.publicKey) { publicKey, _ in
        return mthell_tde2e_zero_block(keyPair.keyId, publicKey, userId, &out)
    }
    let result = takeBytes(out)
    return rc == 0 && !result.isEmpty ? result : nil
}

/// The block adding us on top of the server's last block.
public func telenokTde2eSelfAddBlock(keyPair: TelenokTde2eKeyPair, userId: Int64, previousBlock: Data) -> Data? {
    var out = emptyBytes()
    let rc = withBytes(keyPair.publicKey) { publicKey, _ in
        return withBytes(previousBlock) { block, count in
            return mthell_tde2e_self_add_block(keyPair.keyId, publicKey, userId, block, count, &out)
        }
    }
    let result = takeBytes(out)
    return rc == 0 && !result.isEmpty ? result : nil
}

/// One group call's E2E state. Thread-safe: the library locks the call inside, so encryption on
/// the media thread and block updates elsewhere may overlap.
public final class TelenokTde2eCall {
    private let handle: OpaquePointer
    public let keyPair: TelenokTde2eKeyPair

    private init(handle: OpaquePointer, keyPair: TelenokTde2eKeyPair) {
        self.handle = handle
        self.keyPair = keyPair
    }

    deinit {
        mthell_tde2e_call_free(self.handle)
    }

    /// nil when the block does not parse or apply, we are not in it, or the key already made a
    /// call in this process.
    public static func make(keyPair: TelenokTde2eKeyPair, userId: Int64, latestBlock: Data) -> TelenokTde2eCall? {
        var error: Int32 = 0
        let handle = withBytes(latestBlock) { block, count in
            return mthell_tde2e_call_create(keyPair.keyId, userId, block, count, &error)
        }
        guard let handle else {
            return nil
        }
        return TelenokTde2eCall(handle: handle, keyPair: keyPair)
    }

    /// Our commit/reveal broadcasts waiting to be sent.
    public func takeOutgoingBroadcastBlocks() -> [Data] {
        var result: [Data] = []
        while true {
            var out = emptyBytes()
            let rc = mthell_tde2e_call_next_outbound(self.handle, &out)
            let data = takeBytes(out)
            if rc != 0 || data.isEmpty {
                break
            }
            result.append(data)
        }
        return result
    }

    /// The 64-byte emoji hash once everyone revealed; empty before.
    public func emojiState() -> Data {
        var out = emptyBytes()
        let rc = mthell_tde2e_call_emoji_hash(self.handle, &out)
        let data = takeBytes(out)
        return rc == 0 ? data : Data()
    }

    public func participants() -> [TelenokTde2eParticipant] {
        let count = Int(mthell_tde2e_call_participants(self.handle, nil, nil, nil, 0))
        if count == 0 {
            return []
        }
        var userIds = [Int64](repeating: 0, count: count)
        var publicKeys = [UInt8](repeating: 0, count: 32 * count)
        let filled = min(count, Int(mthell_tde2e_call_participants(self.handle, &userIds, &publicKeys, nil, count)))
        return (0 ..< filled).map { i in
            let key = publicKeys[(32 * i) ..< (32 * i + 32)]
            let internalId = key.map { String(format: "%02x", $0) }.joined()
            return TelenokTde2eParticipant(internalId: internalId, userId: userIds[i])
        }
    }

    /// Seconds each participant took to commit plus reveal in the current verification round.
    public func participantLatencies() -> [Int64: Double] {
        let count = Int(mthell_tde2e_call_latencies(self.handle, nil, nil, 0))
        if count == 0 {
            return [:]
        }
        var userIds = [Int64](repeating: 0, count: count)
        var seconds = [Double](repeating: 0, count: count)
        let filled = min(count, Int(mthell_tde2e_call_latencies(self.handle, &userIds, &seconds, count)))
        var result: [Int64: Double] = [:]
        for i in 0 ..< filled {
            result[userIds[i]] = seconds[i]
        }
        return result
    }

    /// A block from the server; false when it does not apply (the call has failed then).
    public func applyBlock(_ block: Data) -> Bool {
        let rc = withBytes(block) { bytes, count in
            return mthell_tde2e_call_apply_block(self.handle, bytes, count)
        }
        return rc == 0
    }

    /// A participant's verification broadcast from the server.
    public func applyBroadcastBlock(_ block: Data) {
        let _ = withBytes(block) { bytes, count in
            return mthell_tde2e_call_apply_broadcast(self.handle, bytes, count)
        }
    }

    public func generateRemoveParticipantsBlock(_ participantIds: [Int64]) -> Data? {
        var out = emptyBytes()
        let rc = participantIds.withUnsafeBufferPointer { ids in
            return mthell_tde2e_call_remove_participants_block(self.handle, ids.baseAddress, ids.count, &out)
        }
        let result = takeBytes(out)
        return rc == 0 && !result.isEmpty ? result : nil
    }

    public func encrypt(_ message: Data, channelId: Int32, plaintextPrefixLength: Int) -> Data? {
        guard plaintextPrefixLength >= 0 else {
            return nil
        }
        var out = emptyBytes()
        let rc = withBytes(message) { bytes, count in
            return mthell_tde2e_call_encrypt(self.handle, channelId, bytes, count, plaintextPrefixLength, &out)
        }
        let result = takeBytes(out)
        return rc == 0 ? result : nil
    }

    public func decrypt(_ message: Data, userId: Int64) -> Data? {
        var out = emptyBytes()
        let rc = withBytes(message) { bytes, count in
            return mthell_tde2e_call_decrypt(self.handle, userId, bytes, count, &out)
        }
        let result = takeBytes(out)
        return rc == 0 ? result : nil
    }
}
