import Foundation

/// The 2FA password's key derivation as `account.password` describes it
/// (`passwordKdfAlgoSHA256SHA256PBKDF2HMACSHA512iter100000SHA256ModPow`): two salts, the generator and the prime.
public struct TlkPasswordAlgo: Hashable, Sendable, Codable {
    public let salt1: Data
    public let salt2: Data
    public let g: Int32
    public let p: Data

    public init(salt1: Data, salt2: Data, g: Int32, p: Data) {
        self.salt1 = salt1
        self.salt2 = salt2
        self.g = g
        self.p = p
    }
}

/// The server's half of one password check (`srp_id`, `srp_B` of `account.password`). Valid for one attempt.
public struct TlkSRPChallenge: Hashable, Sendable, Codable {
    public let id: Int64
    public let b: Data

    public init(id: Int64, b: Data) {
        self.id = id
        self.b = b
    }
}

/// The client's answer (`inputCheckPasswordSRP srp_id A M1`).
public struct TlkSRPProof: Hashable, Sendable, Codable {
    public let id: Int64
    public let a: Data
    public let m1: Data

    public init(id: Int64, a: Data, m1: Data) {
        self.id = id
        self.a = a
        self.m1 = m1
    }
}

public enum TlkSRPError: Error, Hashable, Sendable {
    /// The prime is not Telegram's 2048-bit safe prime, or the generator does not suit it.
    case unsupportedGroup
    /// A value is out of the safe range (the string names it: "B", "A", "u", "t").
    case unsafeValue(String)
    /// A value does not fit the group's 256 bytes.
    case badSize(String)
    case derivationFailed
}

/// SRP-2048 of Telegram's two-step verification (core.telegram.org/api/srp). Pure computation: the sign-in flow
/// fetches `account.password`, asks for `proof`, and sends it with `auth.checkPassword`.
public enum TlkSRP {
    /// The only group Telegram uses: its 2048-bit safe prime (the same as the DH prime of key exchange).
    public static let telegramPrime = Data(TlkSRP.hexBytes(
        "c71caeb9c6b1c9048e6c522f70f13f73980d40238e3e21c14934d037563d930f48198a0aa7c14058229493d22530f4db" +
        "fa336f6e0ac925139543aed44cce7c3720fd51f69458705ac68cd4fe6b6b13abdc9746512969328454f18faf8c595f64" +
        "2477fe96bb2a941d5bcd1d4ac8cc49880708fa9b378e3c4f3a9060bee67cf9a4a4a695811051907e162753b56b0f6b41" +
        "0dba74d8a84b2a14b3144e0ef1284754fd17ed950d5965b4b9dd46582db1178d169c6bc465b0d6ff9ca3928fef5b9ae4" +
        "e418fc15e83ebea0f87fa9ff5eed70050ded2849f47bf959d956850ce929851f0d8115f635b105ee2e4e15d04b2454bf" +
        "6f4fadf034b10403119cd8e3b92fcc5b"
    ))

    static let iterations = 100_000

    /// The answer to `challenge` for `password` with a fresh secret exponent. Checks the group first (only Telegram's
    /// prime with a generator that suits it; the old client checked an arbitrary safe prime with Miller–Rabin, every
    /// server answer carries this one), then that B and the intermediate value lie in the safe range.
    public static func proof(password: String, algo: TlkPasswordAlgo, challenge: TlkSRPChallenge) throws -> TlkSRPProof {
        guard algo.p == TlkSRP.telegramPrime, TlkSRP.generatorSuits(g: algo.g, p: TlkBigUInt(bigEndian: algo.p)) else {
            throw TlkSRPError.unsupportedGroup
        }
        let p = TlkBigUInt(bigEndian: algo.p)
        var exponent: TlkBigUInt
        repeat {
            exponent = TlkBigUInt(bigEndian: TlkRandom.bytes(256))
        } while exponent.isZero || !(exponent < p)
        return try TlkSRP.compute(password: password, algo: algo, challenge: challenge, exponent: exponent, strict: true)
    }

    /// The answer with a given secret exponent `a` (big-endian): the published test vectors use this. Only the
    /// checks that every group needs (B and t non-zero below p, u non-zero), not the 2048-bit ranges.
    public static func proof(password: String, algo: TlkPasswordAlgo, challenge: TlkSRPChallenge, a: Data) throws -> TlkSRPProof {
        let exponent = TlkBigUInt(bigEndian: a)
        guard !exponent.isZero, exponent < TlkBigUInt(bigEndian: algo.p) else {
            throw TlkSRPError.unsafeValue("a")
        }
        return try TlkSRP.compute(password: password, algo: algo, challenge: challenge, exponent: exponent, strict: false)
    }

    /// The verifier Telegram keeps for a new password (`new_password_hash`): g ^ x mod p, 256 bytes. The caller
    /// first grows salt1 with 32 random bytes of its own (`TlkSRP.grownSalt`), as Telegram requires.
    public static func verifier(password: String, algo: TlkPasswordAlgo) throws -> Data {
        let p = TlkBigUInt(bigEndian: algo.p)
        guard algo.p.count == 256, p.isOdd, algo.g >= 2 else {
            throw TlkSRPError.unsupportedGroup
        }
        let x = TlkBigUInt(bigEndian: try TlkSRP.passwordHash(password: password, salt1: algo.salt1, salt2: algo.salt2))
        guard let v = TlkBigUInt(UInt64(algo.g)).power(x, modulus: p), let bytes = v.bigEndianBytes(width: 256) else {
            throw TlkSRPError.derivationFailed
        }
        return bytes
    }

    /// salt1 for a new password: the server's salt followed by 32 random bytes.
    public static func grownSalt(_ salt1: Data) -> Data {
        return salt1 + TlkRandom.bytes(32)
    }

    /// x = PH2(password, salt1, salt2) =
    /// SH(PBKDF2-HMAC-SHA512(SH(SH(password, salt1), salt2), salt1, 100000), salt2), where SH(d, s) = SHA256(s | d | s).
    public static func passwordHash(password: String, salt1: Data, salt2: Data) throws -> Data {
        let ph1 = TlkSRP.saltedHash(TlkSRP.saltedHash(Data(password.utf8), salt1), salt2)
        guard let stretched = TlkPrimitives.pbkdf2SHA512(password: ph1, salt: salt1, iterations: TlkSRP.iterations, count: 64) else {
            throw TlkSRPError.derivationFailed
        }
        return TlkSRP.saltedHash(stretched, salt2)
    }

    static func compute(password: String, algo: TlkPasswordAlgo, challenge: TlkSRPChallenge, exponent a: TlkBigUInt, strict: Bool) throws -> TlkSRPProof {
        guard algo.p.count == 256 else {
            throw TlkSRPError.badSize("p")
        }
        guard challenge.b.count <= 256 else {
            throw TlkSRPError.badSize("B")
        }
        let p = TlkBigUInt(bigEndian: algo.p)
        guard p.isOdd, algo.g >= 2, algo.g <= 7 else {
            throw TlkSRPError.unsupportedGroup
        }
        let g = TlkBigUInt(UInt64(algo.g))
        let b = TlkBigUInt(bigEndian: challenge.b)
        guard !b.isZero, b < p else {
            throw TlkSRPError.unsafeValue("B")
        }
        if strict && !TlkSRP.isSafe(b, p: p) {
            throw TlkSRPError.unsafeValue("B")
        }

        let gPadded = g.bigEndianBytes(width: 256)!
        let x = TlkBigUInt(bigEndian: try TlkSRP.passwordHash(password: password, salt1: algo.salt1, salt2: algo.salt2))
        guard let v = g.power(x, modulus: p) else {
            throw TlkSRPError.derivationFailed
        }
        let k = TlkBigUInt(bigEndian: TlkPrimitives.sha256(algo.p + gPadded))
        guard let kv = (k * v).remainder(dividingBy: p) else {
            throw TlkSRPError.derivationFailed
        }

        guard let gA = g.power(a, modulus: p), !gA.isZero else {
            throw TlkSRPError.unsafeValue("A")
        }
        if strict && !TlkSRP.isSafe(gA, p: p) {
            throw TlkSRPError.unsafeValue("A")
        }
        let aPadded = gA.bigEndianBytes(width: 256)!
        let bPadded = b.bigEndianBytes(width: 256)!
        let u = TlkBigUInt(bigEndian: TlkPrimitives.sha256(aPadded + bPadded))
        guard !u.isZero else {
            throw TlkSRPError.unsafeValue("u")
        }

        // t = (B - k·v) mod p
        let t: TlkBigUInt
        if let difference = TlkBigUInt.subtracting(b, kv) {
            t = difference
        } else {
            t = TlkBigUInt.subtracting(b + p, kv)!
        }
        guard !t.isZero else {
            throw TlkSRPError.unsafeValue("t")
        }
        if strict && !TlkSRP.isSafe(t, p: p) {
            throw TlkSRPError.unsafeValue("t")
        }

        guard let s = t.power(a + u * x, modulus: p), let sPadded = s.bigEndianBytes(width: 256) else {
            throw TlkSRPError.derivationFailed
        }
        let sessionKey = TlkPrimitives.sha256(sPadded)

        var pXorG = [UInt8](TlkPrimitives.sha256(algo.p))
        let hashG = [UInt8](TlkPrimitives.sha256(gPadded))
        for index in 0 ..< 32 {
            pXorG[index] ^= hashG[index]
        }
        var m1Input = Data(pXorG)
        m1Input.append(TlkPrimitives.sha256(algo.salt1))
        m1Input.append(TlkPrimitives.sha256(algo.salt2))
        m1Input.append(aPadded)
        m1Input.append(bPadded)
        m1Input.append(sessionKey)
        return TlkSRPProof(id: challenge.id, a: aPadded, m1: TlkPrimitives.sha256(m1Input))
    }

    /// 2^(2048-64) < value < p - 2^(2048-64) (core.telegram.org/mtproto/security_guidelines, g_a and g_b checks).
    static func isSafe(_ value: TlkBigUInt, p: TlkBigUInt) -> Bool {
        var bound = [UInt64](repeating: 0, count: 32)
        bound[31] = 1
        let low = TlkBigUInt(limbs: bound)
        guard let high = TlkBigUInt.subtracting(p, low) else {
            return false
        }
        return low < value && value < high
    }

    /// The generator conditions of a safe prime p (the same table the old client used): g = 2 needs p ≡ 7 mod 8,
    /// 3 — p ≡ 2 mod 3, 4 — any, 5 — p ≡ 1, 4 mod 5, 6 — p ≡ 19, 23 mod 24, 7 — p ≡ 3, 5, 6 mod 7.
    static func generatorSuits(g: Int32, p: TlkBigUInt) -> Bool {
        func mod(_ m: UInt64) -> UInt64 {
            return p.remainder(dividingBy: TlkBigUInt(m))?.limbs.first ?? 0
        }
        switch g {
        case 2:
            return mod(8) == 7
        case 3:
            return mod(3) == 2
        case 4:
            return true
        case 5:
            return [1, 4].contains(mod(5))
        case 6:
            return [19, 23].contains(mod(24))
        case 7:
            return [3, 5, 6].contains(mod(7))
        default:
            return false
        }
    }

    static func saltedHash(_ data: Data, _ salt: Data) -> Data {
        return TlkPrimitives.sha256(salt + data + salt)
    }

    static func hexBytes(_ hex: String) -> [UInt8] {
        var out = [UInt8]()
        var iterator = hex.makeIterator()
        while let high = iterator.next(), let low = iterator.next() {
            out.append(UInt8(String([high, low]), radix: 16)!)
        }
        return out
    }
}
