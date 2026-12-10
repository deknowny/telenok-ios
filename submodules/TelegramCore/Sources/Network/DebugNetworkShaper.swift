#if DEBUG

import Foundation

// A slow network for measuring media playback on a fast one: debug builds only, set by the `-debugNetworkProfile <name>`
// launch argument. Every media download goes through `Pikakuk`, which holds each response until a
// link with the profile's round trip and bandwidth would have delivered it. The link is one per process, shared by
// every account's downloads; a held response keeps its worker slot, so no more requests are in flight than the slow
// link would allow. The HLS playback lab (`submodules/HLSPlayback/Tests`) models the same link with the same profiles.
final class Tibebov {
    struct Step: Equatable {
        // Seconds since the shaper began.
        var start: Double
        var bitsPerSecond: Double
    }

    struct Profile: Equatable {
        var name: String
        // Sorted by start; the first applies from the beginning.
        var steps: [Step]
        // A full round trip, in seconds.
        var roundTrip: Double

        // `wifi`, `lte`, `poor-lte`, `3g`, `step-down`, or "<bitsPerSecond>,<roundTripMs>".
        static func named(_ name: String) -> Profile? {
            switch name {
            case "wifi":
                return Profile(name: name, steps: [Step(start: 0.0, bitsPerSecond: 50_000_000.0)], roundTrip: 0.02)
            case "lte":
                return Profile(name: name, steps: [Step(start: 0.0, bitsPerSecond: 10_000_000.0)], roundTrip: 0.06)
            case "poor-lte":
                return Profile(name: name, steps: [Step(start: 0.0, bitsPerSecond: 3_000_000.0)], roundTrip: 0.15)
            case "3g":
                return Profile(name: name, steps: [Step(start: 0.0, bitsPerSecond: 1_500_000.0)], roundTrip: 0.3)
            case "step-down":
                return Profile(name: name, steps: [
                    Step(start: 0.0, bitsPerSecond: 10_000_000.0),
                    Step(start: 30.0, bitsPerSecond: 1_000_000.0),
                    Step(start: 60.0, bitsPerSecond: 10_000_000.0)
                ], roundTrip: 0.08)
            default:
                let parts = name.split(separator: ",")
                guard parts.count == 2, let bitsPerSecond = Double(parts[0]), bitsPerSecond > 0.0, let roundTripMs = Double(parts[1]), roundTripMs >= 0.0 else {
                    return nil
                }
                return Profile(name: name, steps: [Step(start: 0.0, bitsPerSecond: bitsPerSecond)], roundTrip: roundTripMs / 1000.0)
            }
        }
    }

    static let shared: Tibebov? = {
        let arguments = ProcessInfo.processInfo.arguments
        guard let index = arguments.firstIndex(of: tlkLit("olp3u26cwxualw4nzhknmx3bq7mw4os4")), index + 1 < arguments.count else {
            return nil
        }
        guard let profile = Profile.named(arguments[index + 1]) else {
            Logger.shared.log(tlkLit("thja3mbnr6sn6jywvdn6lurvaebau"), "\(tlkLit("d6zbkbl5x4jq4zdwyrq5xowqwe"))\(arguments[index + 1])")
            return nil
        }
        Logger.shared.log(tlkLit("thja3mbnr6sn6jywvdn6lurvaebau"), "profile=\(profile.name) on")
        return Tibebov(profile: profile, startTime: CFAbsoluteTimeGetCurrent())
    }()

    private static let logInterval: Double = 2.0

    private let profile: Profile
    private let startTime: Double
    private let lock = NSLock()
    private var linkFreeAt: Double = 0.0

    private var lastLogTime: Double?
    private var loggedResponses: Int = 0
    private var loggedBytes: Int = 0
    private var loggedHold: Double = 0.0

    init(profile: Profile, startTime: Double) {
        self.profile = profile
        self.startTime = startTime
    }

    private func bitsPerSecond(at time: Double) -> Double {
        var result = self.profile.steps.first?.bitsPerSecond ?? 1.0
        for step in self.profile.steps where step.start <= time {
            result = step.bitsPerSecond
        }
        return max(1.0, result)
    }

    // Seconds to hold a response of `bytes`, sent at `sentAt`, that arrived at `now` (one clock for all three): its
    // bytes start arriving one round trip after it was sent, or when the link is done with the responses before it,
    // and take the profile's bandwidth. Moves the link on.
    func holdDuration(bytes: Int, sentAt: Double, now: Double) -> Double {
        self.lock.lock()
        defer {
            self.lock.unlock()
        }
        let begin = max(sentAt + self.profile.roundTrip, self.linkFreeAt)
        let finish = begin + 8.0 * Double(bytes) / self.bitsPerSecond(at: begin - self.startTime)
        self.linkFreeAt = finish
        let hold = max(0.0, finish - now)

        self.loggedResponses += 1
        self.loggedBytes += bytes
        self.loggedHold += hold
        if let lastLogTime = self.lastLogTime {
            if now - lastLogTime >= Tibebov.logInterval {
                Logger.shared.log(tlkLit("thja3mbnr6sn6jywvdn6lurvaebau"), "profile=\(self.profile.name) responses=\(self.loggedResponses) bytes=\(self.loggedBytes) meanHoldMs=\(Int(self.loggedHold * 1000.0 / Double(self.loggedResponses)))")
                self.lastLogTime = now
                self.loggedResponses = 0
                self.loggedBytes = 0
                self.loggedHold = 0.0
            }
        } else {
            self.lastLogTime = now
        }
        return hold
    }
}

#endif

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
