#if canImport(UIKit)
import Foundation

/// Spec failure class 1 (programmer violation): "Debug asserts with a precise message. Release
/// rejects safely and records a diagnostic." The overridable reporter exists because
/// `assertionFailure` traps the XCTest runner, and the contract suite must OBSERVE violations.
@available(iOS 13.0, *)
enum Fesoda {
    static var reporter: ((String) -> Void)?

    static func report(_ message: String, file: StaticString = #filePath, line: UInt = #line) {
        if let reporter {
            reporter(message)
            return
        }
        #if DEBUG
        assertionFailure("\(tlkLit("3x3epmq5q6srip4wtv6jezsas6k33f5bv4dmih4xqvupabxgj7wom5y"))\(message)", file: file, line: line)
        #else
        NSLog(tlkLit("pbjnckhlgbgq2ktg7iccovzfeogvlwgvfy5ha7e2waoqekrzv2trjxddrq"), message)
        #endif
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
