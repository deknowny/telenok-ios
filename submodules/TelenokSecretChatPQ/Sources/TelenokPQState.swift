import Foundation

/// The hybrid's state of one secret chat, stored next to the chat's `SecretChatState` (one opaque blob, `serialize()`).
public struct TelenokPQState: Equatable {
    public enum Status: UInt8 {
        /// Nothing tried yet.
        case none = 0
        /// Our offer is out; no hybrid key yet.
        case probing = 1
        /// A hybrid key was confirmed by both sides: every later rekey must be hybrid too.
        case established = 2
        /// The peer answered our offer classically (a stock client, or a Telenok below iOS 26) or not at all within
        /// `TelenokPQMachine.offerTimeout`: no more offers in this chat.
        case declined = 3
    }

    /// Our offer: the exchange it rides on, the ML-KEM private key (storable form) and public key, when it was made.
    public struct Offer: Equatable {
        public var exchangeId: Int64
        public var privateKey: Data
        public var publicKey: Data
        public var createdAt: Int32
    }

    /// A KEM message the peer sent for one exchange (its public key, or its ciphertext).
    public struct Received: Equatable {
        public var exchangeId: Int64
        public var data: Data
    }

    /// The responder's side of an exchange: the encapsulated secret and both KEM messages, kept until the exchange's
    /// `acceptKey` is built (possibly again, on a resend) and committed.
    public struct Responder: Equatable {
        public var exchangeId: Int64
        public var sharedSecret: Data
        public var publicKey: Data
        public var ciphertext: Data
    }

    public var status: Status = .none
    public var offer: Offer?
    public var receivedOffer: Received?
    public var receivedAccept: Received?
    public var responder: Responder?
    /// Fingerprints of the hybrid keys installed in this chat's keychain, newest last (at most `maxHybridFingerprints`).
    public var hybridFingerprints: [Int64] = []
    /// Whether the key visualization was already recomputed from the first confirmed hybrid key.
    public var visualizationFromHybrid: Bool = false

    static let maxHybridFingerprints = 8

    public init() {
    }

    mutating func addHybridFingerprint(_ fingerprint: Int64) {
        if !self.hybridFingerprints.contains(fingerprint) {
            self.hybridFingerprints.append(fingerprint)
        }
        if self.hybridFingerprints.count > Self.maxHybridFingerprints {
            self.hybridFingerprints.removeFirst(self.hybridFingerprints.count - Self.maxHybridFingerprints)
        }
    }

    // MARK: - Storage

    private static let storageVersion: UInt8 = 1

    public func serialize() -> Data {
        var w = Dotukodot()
        w.u8(Self.storageVersion)
        w.u8(self.status.rawValue)
        w.u8(self.visualizationFromHybrid ? 1 : 0)
        if let offer = self.offer {
            w.u8(1)
            w.i64(offer.exchangeId)
            w.bytes(offer.privateKey)
            w.bytes(offer.publicKey)
            w.i32(offer.createdAt)
        } else {
            w.u8(0)
        }
        for received in [self.receivedOffer, self.receivedAccept] {
            if let received {
                w.u8(1)
                w.i64(received.exchangeId)
                w.bytes(received.data)
            } else {
                w.u8(0)
            }
        }
        if let responder = self.responder {
            w.u8(1)
            w.i64(responder.exchangeId)
            w.bytes(responder.sharedSecret)
            w.bytes(responder.publicKey)
            w.bytes(responder.ciphertext)
        } else {
            w.u8(0)
        }
        w.u8(UInt8(self.hybridFingerprints.count))
        for fingerprint in self.hybridFingerprints {
            w.i64(fingerprint)
        }
        return w.data
    }

    /// Nil for bytes this version cannot read; the caller then starts from an empty state (the chat stays classical
    /// until a new exchange).
    public init?(serialized data: Data) {
        var r = Reader(buffer: [UInt8](data))
        guard r.u8() == Self.storageVersion, let rawStatus = r.u8(), let status = Status(rawValue: rawStatus), let visualization = r.u8() else {
            return nil
        }
        self.status = status
        self.visualizationFromHybrid = visualization != 0
        guard let hasOffer = r.u8() else {
            return nil
        }
        if hasOffer != 0 {
            guard let exchangeId = r.i64(), let privateKey = r.bytes(), let publicKey = r.bytes(), let createdAt = r.i32() else {
                return nil
            }
            self.offer = Offer(exchangeId: exchangeId, privateKey: privateKey, publicKey: publicKey, createdAt: createdAt)
        }
        var received: [Received?] = []
        for _ in 0 ..< 2 {
            guard let has = r.u8() else {
                return nil
            }
            if has != 0 {
                guard let exchangeId = r.i64(), let bytes = r.bytes() else {
                    return nil
                }
                received.append(Received(exchangeId: exchangeId, data: bytes))
            } else {
                received.append(nil)
            }
        }
        self.receivedOffer = received[0]
        self.receivedAccept = received[1]
        guard let hasResponder = r.u8() else {
            return nil
        }
        if hasResponder != 0 {
            guard let exchangeId = r.i64(), let sharedSecret = r.bytes(), let publicKey = r.bytes(), let ciphertext = r.bytes() else {
                return nil
            }
            self.responder = Responder(exchangeId: exchangeId, sharedSecret: sharedSecret, publicKey: publicKey, ciphertext: ciphertext)
        }
        guard let count = r.u8() else {
            return nil
        }
        for _ in 0 ..< count {
            guard let fingerprint = r.i64() else {
                return nil
            }
            self.hybridFingerprints.append(fingerprint)
        }
        guard r.isAtEnd else {
            return nil
        }
    }
}

private struct Dotukodot {
    var data = Data()

    mutating func u8(_ value: UInt8) {
        self.data.append(value)
    }

    mutating func i32(_ value: Int32) {
        appendLittleEndian(&self.data, UInt32(bitPattern: value))
    }

    mutating func i64(_ value: Int64) {
        appendLittleEndian(&self.data, UInt64(bitPattern: value))
    }

    mutating func bytes(_ value: Data) {
        appendLittleEndian(&self.data, UInt32(value.count))
        self.data.append(value)
    }
}

private struct Reader {
    let buffer: [UInt8]
    var offset = 0

    var isAtEnd: Bool {
        return self.offset == self.buffer.count
    }

    mutating func u8() -> UInt8? {
        guard self.offset + 1 <= self.buffer.count else {
            return nil
        }
        defer { self.offset += 1 }
        return self.buffer[self.offset]
    }

    mutating func i32() -> Int32? {
        guard self.offset + 4 <= self.buffer.count else {
            return nil
        }
        defer { self.offset += 4 }
        return Int32(bitPattern: UInt32(readLittleEndian(self.buffer, at: self.offset, count: 4)))
    }

    mutating func i64() -> Int64? {
        guard self.offset + 8 <= self.buffer.count else {
            return nil
        }
        defer { self.offset += 8 }
        return Int64(bitPattern: readLittleEndian(self.buffer, at: self.offset, count: 8))
    }

    mutating func bytes() -> Data? {
        guard self.offset + 4 <= self.buffer.count else {
            return nil
        }
        let length = Int(readLittleEndian(self.buffer, at: self.offset, count: 4))
        guard self.offset + 4 + length <= self.buffer.count else {
            return nil
        }
        defer { self.offset += 4 + length }
        return Data(self.buffer[(self.offset + 4) ..< (self.offset + 4 + length)])
    }
}
