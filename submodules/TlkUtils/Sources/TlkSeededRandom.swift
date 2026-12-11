import Foundation

// A seeded pseudo-random sequence in [0, 1] (three Tausworthe steps and an LCG, mixed); replaces the LokiRng ObjC
// class (stage 1 of t-telenok-ios-objc-swift-1). Decorative layouts (the profile cover's gifts, the live chat's
// reactions) seed it with an id so that an item lands in the same place every time, so the arithmetic is kept
// bit for bit: 32-bit wrapping integers, Float (not Double) for the state.

private func tausStep(_ z: UInt32, _ s1: UInt32, _ s2: UInt32, _ s3: UInt32, _ m: UInt32) -> UInt32 {
    let b = ((z << s1) ^ z) >> s2
    return ((z & m) << s3) ^ b
}

/// One mixing round: the seed's three Tausworthe steps xor its LCG step.
private func mix(_ seed: UInt32) -> UInt32 {
    let z1 = tausStep(seed, 13, 19, 12, 429496729)
    let z2 = tausStep(seed, 2, 25, 4, 4294967288)
    let z3 = tausStep(seed, 3, 11, 17, 429496280)
    let z4 = 1664525 &* seed &+ 1013904223
    return z1 ^ z2 ^ z3 ^ z4
}

private let seedMultiplier: UInt32 = 1099087573
private let unitScale: Float = 2.3283064365387e-10

private func initialValue(seed0: UInt, seed1: UInt, seed2: UInt) -> Float {
    let seed = UInt32(truncatingIfNeeded: seed0) &* seedMultiplier
    let seedb = UInt32(truncatingIfNeeded: seed1) &* seedMultiplier
    let seedc = UInt32(truncatingIfNeeded: seed2) &* seedMultiplier
    let r1 = mix(seed) ^ seedb
    let r2 = mix(r1) ^ seedc
    return Float(mix(r2)) * unitScale
}

public final class TlkSeededRandom {
    private var value: Float

    public init(seed0: UInt, seed1: UInt, seed2: UInt) {
        self.value = initialValue(seed0: seed0, seed1: seed1, seed2: seed2)
    }

    /// The current value; the next call returns the one derived from it.
    public func next() -> Float {
        // C converted the Float product to uint32_t by truncation; the product is below 2^31 for a value in [0, 1].
        let hashedSeed = UInt32(self.value * Float(seedMultiplier))
        let previous = self.value
        self.value = Float(mix(hashedSeed)) * unitScale
        return previous
    }

    /// The first value of the sequence for these seeds, without keeping a generator.
    public static func value(seed0: UInt, seed1: UInt, seed2: UInt) -> Float {
        return initialValue(seed0: seed0, seed1: seed1, seed2: seed2)
    }
}
