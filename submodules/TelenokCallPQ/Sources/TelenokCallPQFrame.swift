import Foundation
import CryptoKit

/// One message of the hybrid exchange of a Telenok <-> Telenok call (docs/call-pq.md). It travels as call signaling
/// data (`phone.sendSignalingData`), next to the engine's own, and is sealed with a key derived from the call's DH key,
/// so only the two ends of the call can read or forge it.
///
/// Layout: magic "TLPQ" · 4 zero bytes · version u8 · 3 zero bytes · kind u8 · ChaChaPoly box (nonce 12 · body · tag 16).
/// The 13-byte header is the box's authenticated data.
///
/// Why this header: a stock client hands signaling data to tgcalls. Protocols V1/V2 (7.0.0–9.0.0, legacy 2.7.7/5.0.0)
/// decrypt it with the call key and drop it on the 16-byte msg_key check, before any state changes. V3 (12.0.0,
/// 13.0.0) feeds it to its SCTP stack as a packet: bytes 0–11 read as a common header with verification tag 0 (bytes
/// 4–7) and a non-zero checksum (bytes 8–11), so it fails the CRC32c check, and if that ever passed, a zero tag is only
/// accepted for a lone INIT chunk (type 1), while byte 12 (the chunk type) is 0xA1–0xA3. Either way dcsctp discards
/// the packet silently (RFC 4960 §6.8, §8.5.1).
public enum TelenokCallPQFrame: Equatable {
    /// Caller -> callee: the caller's ML-KEM-768 public key.
    case offer(publicKey: Data)
    /// Callee -> caller: the encapsulation to that key; the callee now runs the hybrid key.
    case accept(ciphertext: Data)
    /// Callee -> caller: the offer came after the callee had started its engine with the DH key.
    case decline

    public static let magic = Data("TLPQ".utf8)
    public static let version: UInt8 = 1
    public static let publicKeyLength = 1184
    public static let ciphertextLength = 1088
    static let headerLength = 13
    static let sealOverhead = 12 + 16

    enum Lebuvome: UInt8 {
        case offer = 0xA1
        case accept = 0xA2
        case decline = 0xA3
    }

    /// Which way a frame goes: each direction has its own sealing key, so a frame cannot be reflected back.
    public enum Direction: UInt8 {
        case callerToCallee = 1
        case calleeToCaller = 2
    }

    var kind: Lebuvome {
        switch self {
        case .offer:
            return .offer
        case .accept:
            return .accept
        case .decline:
            return .decline
        }
    }

    var body: Data {
        switch self {
        case let .offer(publicKey):
            return publicKey
        case let .accept(ciphertext):
            return ciphertext
        case .decline:
            return Data()
        }
    }

    static func header(kind: Lebuvome) -> Data {
        var data = Data()
        data.append(magic)
        data.append(contentsOf: [0, 0, 0, 0])
        data.append(version)
        data.append(contentsOf: [0, 0, 0])
        data.append(kind.rawValue)
        return data
    }

    /// True when the bytes carry this exchange's header: such data is never handed to the call engine, whether or not
    /// it opens. Engine data cannot start this way: SCTP packets begin with WebRTC's port 5000 and the encrypted
    /// packets with a 16-byte msg_key.
    public static func hasHeader(_ data: Data) -> Bool {
        let bytes = [UInt8](data.prefix(headerLength))
        guard bytes.count == headerLength, Data(bytes[0 ..< 4]) == magic, bytes[4 ..< 8].allSatisfy({ $0 == 0 }), bytes[8] == version, bytes[9 ..< 12].allSatisfy({ $0 == 0 }) else {
            return false
        }
        return Lebuvome(rawValue: bytes[12]) != nil
    }

    public func seal(key: SymmetricKey) throws -> Data {
        let header = Self.header(kind: self.kind)
        let box = try ChaChaPoly.seal(self.body, using: key, authenticating: header)
        return header + box.combined
    }

    /// Nil for anything that is not a frame sealed with `key`: another call's, the other direction's, a forged or
    /// truncated one, or a body of the wrong size.
    public static func open(_ data: Data, key: SymmetricKey) -> TelenokCallPQFrame? {
        guard hasHeader(data), data.count >= headerLength + sealOverhead else {
            return nil
        }
        let bytes = [UInt8](data)
        let header = Data(bytes[0 ..< headerLength])
        guard let kind = Lebuvome(rawValue: bytes[12]), let box = try? ChaChaPoly.SealedBox(combined: Data(bytes[headerLength...])), let body = try? ChaChaPoly.open(box, using: key, authenticating: header) else {
            return nil
        }
        switch kind {
        case .offer:
            return body.count == publicKeyLength ? .offer(publicKey: body) : nil
        case .accept:
            return body.count == ciphertextLength ? .accept(ciphertext: body) : nil
        case .decline:
            return body.isEmpty ? .decline : nil
        }
    }
}
