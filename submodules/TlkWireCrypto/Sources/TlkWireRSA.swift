import Foundation
import TlkAccess

/// An RSA public key from `-----BEGIN RSA PUBLIC KEY-----` (PKCS#1 `RSAPublicKey`), the only form the old
/// EncryptionProvider accepted. On TlkAccess's TlkBigUInt, the one big-number type of the client (OD-342, plan 1.1):
/// it replaced the ObjC EncryptionProvider protocols and TlkBigNum's second big integer.
public struct TlkRsaPublicKey: Equatable, Sendable {
    public let n: TlkBigUInt
    public let e: TlkBigUInt

    public init(n: TlkBigUInt, e: TlkBigUInt) {
        self.n = n
        self.e = e
    }

    /// `nil` for anything but a PKCS#1 RSA public key PEM (other headers, bad base64, bad DER, even modulus).
    /// MTProto's server and CDN keys come in this form.
    public init?(pem: String) {
        guard let der = tlkPemBody(pem, label: "RSA PUBLIC KEY") else {
            return nil
        }
        self.init(der: der)
    }

    /// A PKCS#1 PEM or an X.509 `-----BEGIN PUBLIC KEY-----` (SubjectPublicKeyInfo with rsaEncryption), the form
    /// Telegram Passport gives the bot's key in (`account.getAuthorizationForm`).
    public init?(anyPem pem: String) {
        if let key = TlkRsaPublicKey(pem: pem) {
            self = key
            return
        }
        guard let der = tlkPemBody(pem, label: "PUBLIC KEY") else {
            return nil
        }
        // SEQUENCE { SEQUENCE { OID rsaEncryption, NULL }, BIT STRING { 0 unused bits, RSAPublicKey } }
        var reader = TlkDerReader(bytes: [UInt8](der))
        guard let info = reader.read(tag: 0x30), reader.isAtEnd else {
            return nil
        }
        var inner = TlkDerReader(bytes: info)
        let rsaEncryption: [UInt8] = [0x06, 0x09, 0x2a, 0x86, 0x48, 0x86, 0xf7, 0x0d, 0x01, 0x01, 0x01]
        guard let algorithm = inner.read(tag: 0x30), algorithm.starts(with: rsaEncryption), let bits = inner.read(tag: 0x03), inner.isAtEnd, bits.first == 0 else {
            return nil
        }
        self.init(der: Data(bits.dropFirst()))
    }

    /// DER `SEQUENCE { INTEGER n, INTEGER e }`.
    public init?(der: Data) {
        var reader = TlkDerReader(bytes: [UInt8](der))
        guard let sequence = reader.read(tag: 0x30), reader.isAtEnd else {
            return nil
        }
        var inner = TlkDerReader(bytes: sequence)
        guard let n = inner.read(tag: 0x02), let e = inner.read(tag: 0x02), inner.isAtEnd else {
            return nil
        }
        // A DER INTEGER with the sign bit set is negative; RSA moduli and exponents never are.
        if n.isEmpty || e.isEmpty || n[0] & 0x80 != 0 || e[0] & 0x80 != 0 {
            return nil
        }
        let modulus = TlkBigUInt(bigEndian: Data(n))
        let exponent = TlkBigUInt(bigEndian: Data(e))
        // An RSA modulus is odd (a product of two odd primes); TlkBigUInt's exponentiation needs that too.
        if exponent.isZero || !modulus.isOdd || modulus <= .one {
            return nil
        }
        self.n = modulus
        self.e = exponent
    }

    /// Modulus length in bytes (`RSA_size`).
    public var size: Int {
        return (self.n.bitWidth + 7) / 8
    }

    /// The key's fingerprint as MTProto names it (MtProtoKit's MTRsaFingerprint): the low 64 bits, little-endian, of
    /// SHA-1 over TL `bytes n` + TL `bytes e` (minimal big-endian bytes).
    public var fingerprint: UInt64 {
        var buffer = Data()
        tlkAppendTLBytes(self.n.bigEndianBytes, to: &buffer)
        tlkAppendTLBytes(self.e.bigEndianBytes, to: &buffer)
        let sha1 = [UInt8](TlkWireHash.sha1(buffer))
        var value: UInt64 = 0
        for index in (12 ..< 20).reversed() {
            value = (value << 8) | UInt64(sha1[index])
        }
        return value
    }

    /// `RSA_public_encrypt(..., RSA_PKCS1_OAEP_PADDING)`: OAEP with SHA-1, MGF1-SHA-1, empty label.
    /// Output is exactly `size` bytes. `nil` when the message is too long. `seed` is for tests (random otherwise).
    public func encryptOAEPSHA1(_ message: Data, seed: Data? = nil) -> Data? {
        let k = self.size
        let hashLength = 20
        if k < 2 * hashLength + 2 || message.count > k - 2 * hashLength - 2 {
            return nil
        }
        let seedBytes: Data
        if let seed {
            guard seed.count == hashLength else {
                return nil
            }
            seedBytes = seed
        } else {
            var generator = SystemRandomNumberGenerator()
            seedBytes = Data((0 ..< hashLength).map { _ in UInt8.random(in: 0 ... 255, using: &generator) })
        }
        var db = TlkWireHash.sha1(Data())
        db.append(Data(count: k - message.count - 2 * hashLength - 2))
        db.append(0x01)
        db.append(message)
        let maskedDB = tlkXor(db, tlkMgf1SHA1(seed: seedBytes, length: db.count))
        let maskedSeed = tlkXor(seedBytes, tlkMgf1SHA1(seed: maskedDB, length: hashLength))
        var encoded = Data([0x00])
        encoded.append(maskedSeed)
        encoded.append(maskedDB)
        guard let c = TlkBigUInt(bigEndian: encoded).power(self.e, modulus: self.n) else {
            return nil
        }
        return c.bigEndianBytes(width: k)
    }
}

/// The DER inside `-----BEGIN <label>-----` … `-----END <label>-----`; nil without both lines or for bad base64.
func tlkPemBody(_ pem: String, label: String) -> Data? {
    let begin = "-----BEGIN \(label)-----"
    let end = "-----END \(label)-----"
    guard let beginRange = pem.range(of: begin), let endRange = pem.range(of: end, range: beginRange.upperBound ..< pem.endIndex) else {
        return nil
    }
    let body = pem[beginRange.upperBound ..< endRange.lowerBound].filter { !$0.isWhitespace }
    return Data(base64Encoded: String(body))
}

/// TL `bytes`: a length byte (or 0xFE and a 3-byte little-endian length from 254 up), the bytes, zero padding to 4.
func tlkAppendTLBytes(_ bytes: Data, to buffer: inout Data) {
    var chunk = Data()
    if bytes.count < 254 {
        chunk.append(UInt8(bytes.count))
    } else {
        chunk.append(0xfe)
        chunk.append(UInt8(truncatingIfNeeded: bytes.count))
        chunk.append(UInt8(truncatingIfNeeded: bytes.count >> 8))
        chunk.append(UInt8(truncatingIfNeeded: bytes.count >> 16))
    }
    chunk.append(bytes)
    while chunk.count % 4 != 0 {
        chunk.append(0)
    }
    buffer.append(chunk)
}

func tlkMgf1SHA1(seed: Data, length: Int) -> Data {
    var output = Data()
    var counter: UInt32 = 0
    while output.count < length {
        var input = seed
        input.append(contentsOf: [UInt8(truncatingIfNeeded: counter >> 24), UInt8(truncatingIfNeeded: counter >> 16), UInt8(truncatingIfNeeded: counter >> 8), UInt8(truncatingIfNeeded: counter)])
        output.append(TlkWireHash.sha1(input))
        counter += 1
    }
    return output.prefix(length)
}

func tlkXor(_ a: Data, _ b: Data) -> Data {
    precondition(a.count == b.count, file: #fileID)
    return Data(zip(a, b).map { $0 ^ $1 })
}

/// Minimal DER reader: definite lengths only, as PKCS#1 public keys use.
struct TlkDerReader {
    let bytes: [UInt8]
    var offset = 0

    init(bytes: [UInt8]) {
        self.bytes = bytes
    }

    var isAtEnd: Bool {
        return self.offset == self.bytes.count
    }

    mutating func read(tag: UInt8) -> [UInt8]? {
        guard self.offset + 2 <= self.bytes.count, self.bytes[self.offset] == tag else {
            return nil
        }
        var cursor = self.offset + 1
        var length = Int(self.bytes[cursor])
        cursor += 1
        if length & 0x80 != 0 {
            let count = length & 0x7f
            if count == 0 || count > 4 || cursor + count > self.bytes.count {
                return nil
            }
            length = 0
            for _ in 0 ..< count {
                length = (length << 8) | Int(self.bytes[cursor])
                cursor += 1
            }
        }
        guard cursor + length <= self.bytes.count else {
            return nil
        }
        let value = Array(self.bytes[cursor ..< cursor + length])
        self.offset = cursor + length
        return value
    }
}
