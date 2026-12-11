import Foundation

/// The two service payloads of the hybrid exchange. They travel in the `random_bytes` field of the
/// `decryptedMessageLayer` wrapper around a `decryptedMessageService(decryptedMessageActionNoop)`: every Telegram
/// client drops `random_bytes` unread and does nothing on a noop, so a stock client that receives an offer ignores
/// it silently, and our own client never stores either as a message.
///
/// Layout (little-endian): magic "TLNKPQ" · version u8 · kind u8 · exchange id i64 · body length u16 · body.
/// The exchange id is the PFS rekey session (`decryptedMessageActionRequestKey.exchange_id`) the payload belongs to.
public enum TelenokPQMessage: Equatable {
    /// The initiator's ML-KEM-768 public key, sent right before its `requestKey` of the same exchange.
    case offer(exchangeId: Int64, publicKey: Data)
    /// The responder's encapsulation to that key, sent right before its `acceptKey` of the same exchange.
    case accept(exchangeId: Int64, ciphertext: Data)

    public static let magic = Data("TLNKPQ".utf8)
    public static let version: UInt8 = 1
    public static let publicKeyLength = 1184
    public static let ciphertextLength = 1088
    static let headerLength = 6 + 1 + 1 + 8 + 2

    private enum Lebuvome: UInt8 {
        case offer = 1
        case accept = 2
    }

    public var exchangeId: Int64 {
        switch self {
        case let .offer(exchangeId, _), let .accept(exchangeId, _):
            return exchangeId
        }
    }

    public func serialize() -> Data {
        let kind: Lebuvome
        let body: Data
        switch self {
        case let .offer(_, publicKey):
            kind = .offer
            body = publicKey
        case let .accept(_, ciphertext):
            kind = .accept
            body = ciphertext
        }
        var data = Data()
        data.reserveCapacity(Self.headerLength + body.count)
        data.append(Self.magic)
        data.append(Self.version)
        data.append(kind.rawValue)
        appendLittleEndian(&data, UInt64(bitPattern: self.exchangeId))
        appendLittleEndian(&data, UInt16(body.count))
        data.append(body)
        return data
    }

    /// Nil for anything that is not exactly a payload of this version: ordinary random bytes, a later version, a
    /// truncated or oversized body. Such bytes are dropped like any other `random_bytes`.
    public static func parse(_ data: Data) -> TelenokPQMessage? {
        let bytes = [UInt8](data)
        guard bytes.count >= headerLength, Data(bytes[0 ..< 6]) == magic, bytes[6] == version, let kind = Lebuvome(rawValue: bytes[7]) else {
            return nil
        }
        let exchangeId = Int64(bitPattern: readLittleEndian(bytes, at: 8, count: 8))
        let length = Int(readLittleEndian(bytes, at: 16, count: 2))
        guard bytes.count == headerLength + length else {
            return nil
        }
        let body = Data(bytes[headerLength...])
        switch kind {
        case .offer:
            guard length == publicKeyLength else {
                return nil
            }
            return .offer(exchangeId: exchangeId, publicKey: body)
        case .accept:
            guard length == ciphertextLength else {
                return nil
            }
            return .accept(exchangeId: exchangeId, ciphertext: body)
        }
    }
}

func appendLittleEndian<T: FixedWidthInteger>(_ data: inout Data, _ value: T) {
    var little = value.littleEndian
    withUnsafeBytes(of: &little) { data.append(contentsOf: $0) }
}

func readLittleEndian(_ bytes: [UInt8], at offset: Int, count: Int) -> UInt64 {
    var value: UInt64 = 0
    for i in 0 ..< count {
        value |= UInt64(bytes[offset + i]) << (8 * UInt64(i))
    }
    return value
}
