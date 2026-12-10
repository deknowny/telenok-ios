import Foundation

/// An unsigned integer of any width: little-endian 64-bit limbs, no zero limbs on top (zero has none). Enough
/// arithmetic for SRP over Telegram's 2048-bit group: big-endian bytes in and out, comparison, sum, difference,
/// product, remainder and Montgomery exponentiation by an odd modulus. Not constant-time (neither are the old client's
/// OpenSSL calls nor mthell's num-bigint for this: the password check is one exchange, the secret exponent is fresh).
public struct TlkBigUInt: Hashable, Comparable, Sendable, CustomStringConvertible {
    public private(set) var limbs: [UInt64]

    public init(limbs: [UInt64]) {
        self.limbs = limbs
        self.normalize()
    }

    public init(_ value: UInt64) {
        self.limbs = value == 0 ? [] : [value]
    }

    /// The number the big-endian bytes spell (leading zero bytes allowed).
    public init(bigEndian bytes: Data) {
        let raw = [UInt8](bytes)
        var limbs = [UInt64](repeating: 0, count: (raw.count + 7) / 8)
        for (index, byte) in raw.reversed().enumerated() {
            limbs[index / 8] |= UInt64(byte) << UInt64((index % 8) * 8)
        }
        self.init(limbs: limbs)
    }

    public static let zero = TlkBigUInt(limbs: [])
    public static let one = TlkBigUInt(1)

    public var isZero: Bool {
        return self.limbs.isEmpty
    }

    public var isOdd: Bool {
        return (self.limbs.first ?? 0) & 1 == 1
    }

    /// Bits up to the highest set one (zero has none).
    public var bitWidth: Int {
        guard let top = self.limbs.last else {
            return 0
        }
        return self.limbs.count * 64 - top.leadingZeroBitCount
    }

    public func bit(_ index: Int) -> Bool {
        let limb = index / 64
        if limb >= self.limbs.count {
            return false
        }
        return (self.limbs[limb] >> UInt64(index % 64)) & 1 == 1
    }

    /// Minimal big-endian bytes (zero is empty).
    public var bigEndianBytes: Data {
        var out = [UInt8]()
        out.reserveCapacity(self.limbs.count * 8)
        for limb in self.limbs.reversed() {
            for shift in stride(from: 56, through: 0, by: -8) {
                out.append(UInt8(truncatingIfNeeded: limb >> UInt64(shift)))
            }
        }
        if let first = out.firstIndex(where: { $0 != 0 }) {
            return Data(out[first...])
        }
        return Data()
    }

    /// Big-endian bytes left-padded with zeros to `width`; nil if the number needs more.
    public func bigEndianBytes(width: Int) -> Data? {
        let minimal = self.bigEndianBytes
        if minimal.count > width {
            return nil
        }
        return Data(count: width - minimal.count) + minimal
    }

    public var description: String {
        let hex = self.bigEndianBytes.map { String(format: "%02x", $0) }.joined()
        return hex.isEmpty ? "0x0" : "0x" + hex
    }

    public static func < (lhs: TlkBigUInt, rhs: TlkBigUInt) -> Bool {
        return TlkBigUInt.compare(lhs.limbs, rhs.limbs) < 0
    }

    public static func + (lhs: TlkBigUInt, rhs: TlkBigUInt) -> TlkBigUInt {
        let count = max(lhs.limbs.count, rhs.limbs.count)
        var out = [UInt64](repeating: 0, count: count + 1)
        var carry: UInt64 = 0
        for index in 0 ..< count {
            let a = index < lhs.limbs.count ? lhs.limbs[index] : 0
            let b = index < rhs.limbs.count ? rhs.limbs[index] : 0
            let (s1, c1) = a.addingReportingOverflow(b)
            let (s2, c2) = s1.addingReportingOverflow(carry)
            out[index] = s2
            carry = (c1 ? 1 : 0) + (c2 ? 1 : 0)
        }
        out[count] = carry
        return TlkBigUInt(limbs: out)
    }

    /// `lhs - rhs`; nil when `rhs` is the larger one.
    public static func subtracting(_ lhs: TlkBigUInt, _ rhs: TlkBigUInt) -> TlkBigUInt? {
        if lhs < rhs {
            return nil
        }
        var out = lhs.limbs
        TlkBigUInt.subtractInPlace(&out, rhs.limbs)
        return TlkBigUInt(limbs: out)
    }

    public static func * (lhs: TlkBigUInt, rhs: TlkBigUInt) -> TlkBigUInt {
        if lhs.isZero || rhs.isZero {
            return .zero
        }
        var out = [UInt64](repeating: 0, count: lhs.limbs.count + rhs.limbs.count)
        for i in 0 ..< lhs.limbs.count {
            var carry: UInt64 = 0
            let a = lhs.limbs[i]
            for j in 0 ..< rhs.limbs.count {
                let (hi, lo) = a.multipliedFullWidth(by: rhs.limbs[j])
                let (s1, c1) = lo.addingReportingOverflow(out[i + j])
                let (s2, c2) = s1.addingReportingOverflow(carry)
                out[i + j] = s2
                carry = hi &+ (c1 ? 1 : 0) &+ (c2 ? 1 : 0)
            }
            out[i + rhs.limbs.count] = carry
        }
        return TlkBigUInt(limbs: out)
    }

    /// The remainder by `modulus` (bit-by-bit long division: a handful of calls per password check). Nil for zero.
    public func remainder(dividingBy modulus: TlkBigUInt) -> TlkBigUInt? {
        if modulus.isZero {
            return nil
        }
        if self < modulus {
            return self
        }
        let width = modulus.limbs.count + 1
        var rest = [UInt64](repeating: 0, count: width)
        for index in stride(from: self.bitWidth - 1, through: 0, by: -1) {
            var carry: UInt64 = self.bit(index) ? 1 : 0
            for limb in 0 ..< width {
                let next = rest[limb] >> 63
                rest[limb] = (rest[limb] << 1) | carry
                carry = next
            }
            if TlkBigUInt.compare(rest, modulus.limbs) >= 0 {
                TlkBigUInt.subtractInPlace(&rest, modulus.limbs)
            }
        }
        return TlkBigUInt(limbs: rest)
    }

    /// `self ^ exponent mod modulus` for an odd modulus above one (Montgomery form); nil otherwise.
    public func power(_ exponent: TlkBigUInt, modulus: TlkBigUInt) -> TlkBigUInt? {
        guard modulus.isOdd, modulus > .one, let base = self.remainder(dividingBy: modulus) else {
            return nil
        }
        let field = TlkMontgomery(modulus: modulus)
        let baseForm = field.enter(base)
        var result = field.enter(.one)
        for index in stride(from: exponent.bitWidth - 1, through: 0, by: -1) {
            result = field.multiply(result, result)
            if exponent.bit(index) {
                result = field.multiply(result, baseForm)
            }
        }
        return field.leave(result)
    }

    private mutating func normalize() {
        while let last = self.limbs.last, last == 0 {
            self.limbs.removeLast()
        }
    }

    /// Compares limb arrays as numbers (zero limbs on top allowed).
    static func compare(_ lhs: [UInt64], _ rhs: [UInt64]) -> Int {
        let count = max(lhs.count, rhs.count)
        for index in stride(from: count - 1, through: 0, by: -1) {
            let a = index < lhs.count ? lhs[index] : 0
            let b = index < rhs.count ? rhs[index] : 0
            if a != b {
                return a < b ? -1 : 1
            }
        }
        return 0
    }

    /// `lhs -= rhs`, the caller knowing `lhs >= rhs`.
    static func subtractInPlace(_ lhs: inout [UInt64], _ rhs: [UInt64]) {
        var borrow: UInt64 = 0
        for index in 0 ..< lhs.count {
            let b = index < rhs.count ? rhs[index] : 0
            let (d1, o1) = lhs[index].subtractingReportingOverflow(b)
            let (d2, o2) = d1.subtractingReportingOverflow(borrow)
            lhs[index] = d2
            borrow = (o1 ? 1 : 0) + (o2 ? 1 : 0)
        }
    }
}

/// Montgomery arithmetic modulo an odd number (CIOS multiplication, R = 2^(64·limbs)).
struct TlkMontgomery {
    let modulus: [UInt64]
    let inverse: UInt64
    let rSquared: [UInt64]

    init(modulus: TlkBigUInt) {
        self.modulus = modulus.limbs
        // -m⁻¹ mod 2⁶⁴ by Newton's iteration (each step doubles the correct low bits).
        let m0 = modulus.limbs[0]
        var inverse: UInt64 = 1
        for _ in 0 ..< 6 {
            inverse = inverse &* (2 &- m0 &* inverse)
        }
        self.inverse = 0 &- inverse
        let r2 = TlkBigUInt(limbs: [UInt64](repeating: 0, count: 2 * modulus.limbs.count) + [1])
        self.rSquared = TlkMontgomery.padded(r2.remainder(dividingBy: modulus)!.limbs, to: modulus.limbs.count)
    }

    /// `x · R mod m` for `x < m`.
    func enter(_ value: TlkBigUInt) -> [UInt64] {
        return self.multiply(TlkMontgomery.padded(value.limbs, to: self.modulus.count), self.rSquared)
    }

    func leave(_ value: [UInt64]) -> TlkBigUInt {
        var one = [UInt64](repeating: 0, count: self.modulus.count)
        one[0] = 1
        return TlkBigUInt(limbs: self.multiply(value, one))
    }

    /// `a · b · R⁻¹ mod m` for `a, b < m` (both `modulus.count` limbs long).
    func multiply(_ a: [UInt64], _ b: [UInt64]) -> [UInt64] {
        let n = self.modulus.count
        var t = [UInt64](repeating: 0, count: n + 2)
        for i in 0 ..< n {
            var carry: UInt64 = 0
            let bi = b[i]
            for j in 0 ..< n {
                let (hi, lo) = a[j].multipliedFullWidth(by: bi)
                let (s1, c1) = lo.addingReportingOverflow(t[j])
                let (s2, c2) = s1.addingReportingOverflow(carry)
                t[j] = s2
                carry = hi &+ (c1 ? 1 : 0) &+ (c2 ? 1 : 0)
            }
            let (top, topCarry) = t[n].addingReportingOverflow(carry)
            t[n] = top
            t[n + 1] = topCarry ? 1 : 0

            let q = t[0] &* self.inverse
            let (hi0, lo0) = q.multipliedFullWidth(by: self.modulus[0])
            let (_, c0) = lo0.addingReportingOverflow(t[0])
            carry = hi0 &+ (c0 ? 1 : 0)
            for j in 1 ..< n {
                let (hi, lo) = q.multipliedFullWidth(by: self.modulus[j])
                let (s1, c1) = lo.addingReportingOverflow(t[j])
                let (s2, c2) = s1.addingReportingOverflow(carry)
                t[j - 1] = s2
                carry = hi &+ (c1 ? 1 : 0) &+ (c2 ? 1 : 0)
            }
            let (shifted, shiftedCarry) = t[n].addingReportingOverflow(carry)
            t[n - 1] = shifted
            t[n] = t[n + 1] &+ (shiftedCarry ? 1 : 0)
            t[n + 1] = 0
        }
        var result = Array(t[0 ..< n + 1])
        if TlkBigUInt.compare(result, self.modulus) >= 0 {
            TlkBigUInt.subtractInPlace(&result, self.modulus)
        }
        return Array(result[0 ..< n])
    }

    static func padded(_ limbs: [UInt64], to count: Int) -> [UInt64] {
        if limbs.count >= count {
            return limbs
        }
        return limbs + [UInt64](repeating: 0, count: count - limbs.count)
    }
}
