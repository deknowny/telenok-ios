import Foundation
import TlkAccess

/// Diffie–Hellman for secret chats, calls and the 2FA password's SRP (MTExp, MTCheckIsSafeG, MTCheckMod,
/// MTCheckIsSafePrime, MTCheckIsSafeGAOrB, MTCheckIsSafeB). Numbers are big-endian bytes, as the TL layer carries them.
/// Not constant-time (TlkBigUInt): the exponents are fresh per exchange, as in TlkSRP.
public enum TlkWireDH {
    /// MTExp: `base ^ exponent mod modulus`, minimal big-endian bytes (zero is empty, as BN_bn2bin writes it). nil for
    /// an even modulus or one below 3; every DH modulus here is an odd prime.
    public static func power(base: Data, exponent: Data, modulus: Data) -> Data? {
        let m = TlkBigUInt(bigEndian: modulus)
        guard let result = TlkBigUInt(bigEndian: base).power(TlkBigUInt(bigEndian: exponent), modulus: m) else {
            return nil
        }
        return result.bigEndianBytes
    }

    /// MTModSub: `(a - b) mod modulus` in [0, modulus), minimal bytes; nil for a zero modulus.
    public static func modSub(_ a: Data, _ b: Data, modulus: Data) -> Data? {
        let m = TlkBigUInt(bigEndian: modulus)
        guard let ar = TlkBigUInt(bigEndian: a).remainder(dividingBy: m), let br = TlkBigUInt(bigEndian: b).remainder(dividingBy: m) else {
            return nil
        }
        if let difference = TlkBigUInt.subtracting(ar, br) {
            return difference.bigEndianBytes
        }
        return TlkBigUInt.subtracting(ar + m, br)?.bigEndianBytes
    }

    /// MTModMul: `(a · b) mod modulus`, minimal bytes; nil for a zero modulus.
    public static func modMul(_ a: Data, _ b: Data, modulus: Data) -> Data? {
        return (TlkBigUInt(bigEndian: a) * TlkBigUInt(bigEndian: b)).remainder(dividingBy: TlkBigUInt(bigEndian: modulus))?.bigEndianBytes
    }

    /// MTMul: `a · b`, minimal bytes.
    public static func mul(_ a: Data, _ b: Data) -> Data? {
        return (TlkBigUInt(bigEndian: a) * TlkBigUInt(bigEndian: b)).bigEndianBytes
    }

    /// MTAdd: `a + b`, minimal bytes.
    public static func add(_ a: Data, _ b: Data) -> Data? {
        return (TlkBigUInt(bigEndian: a) + TlkBigUInt(bigEndian: b)).bigEndianBytes
    }

    /// MTIsZero.
    public static func isZero(_ value: Data) -> Bool {
        return TlkBigUInt(bigEndian: value).isZero
    }

    /// MTCheckIsSafeG: the generators Telegram's DH config may name.
    public static func isSafeG(_ g: UInt32) -> Bool {
        return g >= 2 && g <= 7
    }

    /// MTCheckMod without its cache: the residue of `p` that makes `g` generate the subgroup of order (p-1)/2.
    public static func checkMod(p: Data, g: UInt32) -> Bool {
        let number = TlkBigUInt(bigEndian: p)
        func mod(_ value: UInt64) -> UInt64 {
            return TlkWireDH.smallRemainder(number, value)
        }
        switch g {
        case 2:
            return mod(8) == 7
        case 3:
            return mod(3) == 2
        case 4:
            return true
        case 5:
            let r = mod(5)
            return r == 1 || r == 4
        case 6:
            let r = mod(24)
            return r == 19 || r == 23
        case 7:
            let r = mod(7)
            return r == 3 || r == 5 || r == 6
        default:
            return false
        }
    }

    /// MTCheckIsSafePrime: 2048 bits with the top bit set, and both p and (p-1)/2 prime (64 Miller–Rabin rounds
    /// each, as BN_is_prime_ex(…, 64)). Telegram's own prime is known and answers at once; another one is tested once
    /// per process (MtProtoKit kept the verdict in its keychain; the server sends the same prime every time).
    public static func isSafePrime(_ p: Data) -> Bool {
        if let known = TlkWireDH.primeVerdicts.value(for: p) {
            return known
        }
        let verdict = TlkWireDH.testSafePrime(p)
        TlkWireDH.primeVerdicts.set(verdict, for: p)
        return verdict
    }

    static func testSafePrime(_ p: Data) -> Bool {
        if p.count != 256 {
            return false
        }
        if p[p.startIndex] & 0x80 == 0 {
            return false
        }
        if p == TlkWireDH.telegramPrime {
            return true
        }
        let number = TlkBigUInt(bigEndian: p)
        if !TlkWireDH.isProbablePrime(number, rounds: 64) {
            return false
        }
        guard let minusOne = TlkBigUInt.subtracting(number, .one) else {
            return false
        }
        return TlkWireDH.isProbablePrime(TlkWireDH.shiftedRight(minusOne, by: 1), rounds: 64)
    }

    /// MTCheckIsSafeGAOrB: 1 < x < p - 1 and 2^1984 < x < p - 2^1984 (the server's and our public values).
    public static func isSafeGAOrB(_ value: Data, p: Data) -> Bool {
        let x = TlkBigUInt(bigEndian: value)
        let prime = TlkBigUInt(bigEndian: p)
        guard TlkBigUInt.one < x, let primeMinusOne = TlkBigUInt.subtracting(prime, .one), x < primeMinusOne else {
            return false
        }
        let bound = TlkWireDH.powerOfTwo(2048 - 64)
        guard bound < x, let upper = TlkBigUInt.subtracting(prime, bound) else {
            return false
        }
        return x < upper
    }

    /// MTCheckIsSafeB: 0 < B < p (SRP's server value).
    public static func isSafeB(_ b: Data, p: Data) -> Bool {
        let value = TlkBigUInt(bigEndian: b)
        return !value.isZero && value < TlkBigUInt(bigEndian: p)
    }

    // MARK: Parts

    private static let primeVerdicts = TlkWirePrimeVerdicts()

    /// Telegram's 2048-bit DH prime (MTEncryption.m's goodPrime0, the one the server sends).
    static let telegramPrime = Data([
        0xc7, 0x1c, 0xae, 0xb9, 0xc6, 0xb1, 0xc9, 0x04, 0x8e, 0x6c, 0x52, 0x2f,
        0x70, 0xf1, 0x3f, 0x73, 0x98, 0x0d, 0x40, 0x23, 0x8e, 0x3e, 0x21, 0xc1,
        0x49, 0x34, 0xd0, 0x37, 0x56, 0x3d, 0x93, 0x0f, 0x48, 0x19, 0x8a, 0x0a,
        0xa7, 0xc1, 0x40, 0x58, 0x22, 0x94, 0x93, 0xd2, 0x25, 0x30, 0xf4, 0xdb,
        0xfa, 0x33, 0x6f, 0x6e, 0x0a, 0xc9, 0x25, 0x13, 0x95, 0x43, 0xae, 0xd4,
        0x4c, 0xce, 0x7c, 0x37, 0x20, 0xfd, 0x51, 0xf6, 0x94, 0x58, 0x70, 0x5a,
        0xc6, 0x8c, 0xd4, 0xfe, 0x6b, 0x6b, 0x13, 0xab, 0xdc, 0x97, 0x46, 0x51,
        0x29, 0x69, 0x32, 0x84, 0x54, 0xf1, 0x8f, 0xaf, 0x8c, 0x59, 0x5f, 0x64,
        0x24, 0x77, 0xfe, 0x96, 0xbb, 0x2a, 0x94, 0x1d, 0x5b, 0xcd, 0x1d, 0x4a,
        0xc8, 0xcc, 0x49, 0x88, 0x07, 0x08, 0xfa, 0x9b, 0x37, 0x8e, 0x3c, 0x4f,
        0x3a, 0x90, 0x60, 0xbe, 0xe6, 0x7c, 0xf9, 0xa4, 0xa4, 0xa6, 0x95, 0x81,
        0x10, 0x51, 0x90, 0x7e, 0x16, 0x27, 0x53, 0xb5, 0x6b, 0x0f, 0x6b, 0x41,
        0x0d, 0xba, 0x74, 0xd8, 0xa8, 0x4b, 0x2a, 0x14, 0xb3, 0x14, 0x4e, 0x0e,
        0xf1, 0x28, 0x47, 0x54, 0xfd, 0x17, 0xed, 0x95, 0x0d, 0x59, 0x65, 0xb4,
        0xb9, 0xdd, 0x46, 0x58, 0x2d, 0xb1, 0x17, 0x8d, 0x16, 0x9c, 0x6b, 0xc4,
        0x65, 0xb0, 0xd6, 0xff, 0x9c, 0xa3, 0x92, 0x8f, 0xef, 0x5b, 0x9a, 0xe4,
        0xe4, 0x18, 0xfc, 0x15, 0xe8, 0x3e, 0xbe, 0xa0, 0xf8, 0x7f, 0xa9, 0xff,
        0x5e, 0xed, 0x70, 0x05, 0x0d, 0xed, 0x28, 0x49, 0xf4, 0x7b, 0xf9, 0x59,
        0xd9, 0x56, 0x85, 0x0c, 0xe9, 0x29, 0x85, 0x1f, 0x0d, 0x81, 0x15, 0xf6,
        0x35, 0xb1, 0x05, 0xee, 0x2e, 0x4e, 0x15, 0xd0, 0x4b, 0x24, 0x54, 0xbf,
        0x6f, 0x4f, 0xad, 0xf0, 0x34, 0xb1, 0x04, 0x03, 0x11, 0x9c, 0xd8, 0xe3,
        0xb9, 0x2f, 0xcc, 0x5b,
    ])

    private static let smallPrimes: [UInt64] = [
        3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, 53, 59, 61, 67, 71, 73, 79, 83, 89, 97,
        101, 103, 107, 109, 113, 127, 131, 137, 139, 149, 151, 157, 163, 167, 173, 179, 181, 191, 193, 197, 199,
    ]

    /// Trial division by the small primes, then `rounds` Miller–Rabin rounds with random bases in [2, n-2].
    static func isProbablePrime(_ n: TlkBigUInt, rounds: Int) -> Bool {
        if n < TlkBigUInt(4) {
            return n == TlkBigUInt(2) || n == TlkBigUInt(3)
        }
        if !n.isOdd {
            return false
        }
        for prime in TlkWireDH.smallPrimes {
            if n == TlkBigUInt(prime) {
                return true
            }
            if TlkWireDH.smallRemainder(n, prime) == 0 {
                return false
            }
        }
        guard let nMinusOne = TlkBigUInt.subtracting(n, .one), let nMinusThree = TlkBigUInt.subtracting(n, TlkBigUInt(3)) else {
            return false
        }
        // n - 1 = d · 2^s with d odd.
        var s = 0
        while !nMinusOne.bit(s) {
            s += 1
        }
        let d = TlkWireDH.shiftedRight(nMinusOne, by: s)
        let two = TlkBigUInt(2)
        var generator = SystemRandomNumberGenerator()
        let width = (n.bitWidth + 7) / 8 + 8
        for _ in 0 ..< rounds {
            var raw = [UInt8](repeating: 0, count: width)
            for index in 0 ..< width {
                raw[index] = UInt8.random(in: .min ... .max, using: &generator)
            }
            // a in [2, n - 2]: 2 + (random mod (n - 3)).
            guard let offset = TlkBigUInt(bigEndian: Data(raw)).remainder(dividingBy: nMinusThree) else {
                return false
            }
            let a = offset + two
            guard var x = a.power(d, modulus: n) else {
                return false
            }
            if x == .one || x == nMinusOne {
                continue
            }
            var witnessed = true
            var step = 1
            while step < s {
                guard let squared = x.power(two, modulus: n) else {
                    return false
                }
                x = squared
                if x == nMinusOne {
                    witnessed = false
                    break
                }
                if x == .one {
                    break
                }
                step += 1
            }
            if witnessed {
                return false
            }
        }
        return true
    }

    /// `value mod divisor` for a small divisor (below 2^32), limb by limb.
    static func smallRemainder(_ value: TlkBigUInt, _ divisor: UInt64) -> UInt64 {
        precondition(divisor > 0 && divisor < (1 << 32), file: #fileID)
        var rest: UInt64 = 0
        for limb in value.limbs.reversed() {
            // (rest · 2^64 + limb) mod divisor, in two 32-bit halves so nothing overflows.
            rest = ((rest << 32) | (limb >> 32)) % divisor
            rest = ((rest << 32) | (limb & 0xffff_ffff)) % divisor
        }
        return rest
    }

    static func shiftedRight(_ value: TlkBigUInt, by bits: Int) -> TlkBigUInt {
        let limbShift = bits / 64
        let bitShift = UInt64(bits % 64)
        let limbs = value.limbs
        if limbShift >= limbs.count {
            return .zero
        }
        var out = [UInt64](repeating: 0, count: limbs.count - limbShift)
        for index in 0 ..< out.count {
            let low = limbs[index + limbShift] >> bitShift
            let high: UInt64
            if bitShift != 0 && index + limbShift + 1 < limbs.count {
                high = limbs[index + limbShift + 1] << (64 - bitShift)
            } else {
                high = 0
            }
            out[index] = low | high
        }
        return TlkBigUInt(limbs: out)
    }

    static func powerOfTwo(_ exponent: Int) -> TlkBigUInt {
        var limbs = [UInt64](repeating: 0, count: exponent / 64 + 1)
        limbs[exponent / 64] = 1 << UInt64(exponent % 64)
        return TlkBigUInt(limbs: limbs)
    }
}

/// The safe-prime verdicts of this process.
private final class TlkWirePrimeVerdicts: @unchecked Sendable {
    private let lock = NSLock()
    private var verdicts: [Data: Bool] = [:]

    func value(for prime: Data) -> Bool? {
        self.lock.lock()
        defer {
            self.lock.unlock()
        }
        return self.verdicts[prime]
    }

    func set(_ verdict: Bool, for prime: Data) {
        self.lock.lock()
        defer {
            self.lock.unlock()
        }
        self.verdicts[prime] = verdict
    }
}
