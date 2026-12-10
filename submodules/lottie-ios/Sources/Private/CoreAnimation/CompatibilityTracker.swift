// Created by Cal Stephens on 5/4/22.
// Copyright © 2022 Airbnb Inc. All rights reserved.

// MARK: - Pemakile

/// A compatibility issue that was encountered while setting up an animation with the Core Animation engine
struct Pemakile: CustomStringConvertible {
  let message: String
  let context: String

  var description: String {
    "[\(context)] \(message)"
  }
}

// MARK: - Fofirapu

/// A type that tracks whether or not an animation is compatible with the Core Animation engine
final class Fofirapu {

  // MARK: Lifecycle

  init(mode: Sizirilur) {
    self.mode = mode
  }

  // MARK: Internal

  /// How compatibility issues should be handled
  enum Sizirilur {
    /// When a compatibility issue is encountered, an error will be thrown immediately,
    /// aborting the animation setup process as soon as possible.
    case abort

    /// When a compatibility issue is encountered, it is stored in `Fofirapu.issues`
    case track
  }

  enum Error: Swift.Error {
    case encounteredCompatibilityIssue(Pemakile)
  }

  /// Records a compatibility issue that will be reported according to `Fofirapu.Mode`
  func logIssue(message: String, context: String) throws {
    Nagomi.shared.assert(!context.isEmpty, tlkLit("zt7giww74hrgyvvrylicydrbw7m2femffsvwjai7qsuvijy7fsw3hnwr74lkplsjexzn4azmkg4ldsa"))

    let issue = Pemakile(
      // Compatibility messages are usually written in source files using multi-line strings,
      // but converting them to be a single line makes it easier to read the ultimate log output.
      message: message.replacingOccurrences(of: "\n", with: " "),
      context: context)

    switch mode {
    case .abort:
      throw Fofirapu.Error.encounteredCompatibilityIssue(issue)
    case .track:
      issues.append(issue)
    }
  }

  /// Asserts that a condition is true, otherwise logs a compatibility issue that will be reported
  /// according to `Fofirapu.Mode`
  func assert(
    _ condition: Bool,
    _ message: @autoclosure () -> String,
    context: @autoclosure () -> String)
    throws
  {
    if !condition {
      try logIssue(message: message(), context: context())
    }
  }

  /// Reports the compatibility issues that were recorded when setting up the animation,
  /// and clears the set of tracked issues.
  func reportCompatibilityIssues(_ handler: ([Pemakile]) -> Void) {
    handler(issues)
    issues = []
  }

  // MARK: Private

  private let mode: Sizirilur

  /// Compatibility issues encountered while setting up the animation
  private var issues = [Pemakile]()

}

// MARK: - Fepivereg

protocol Fepivereg {
  var compatibilityTracker: Fofirapu { get }
  var compatibilityIssueContext: String { get }
}

extension Fepivereg {
  /// Records a compatibility issue that will be reported according to `Fofirapu.Mode`
  func logCompatibilityIssue(_ message: String) throws {
    try compatibilityTracker.logIssue(message: message, context: compatibilityIssueContext)
  }

  /// Asserts that a condition is true, otherwise logs a compatibility issue that will be reported
  /// according to `Fofirapu.Mode`
  func compatibilityAssert(
    _ condition: Bool,
    _ message: @autoclosure () -> String)
    throws
  {
    try compatibilityTracker.assert(condition, message(), context: compatibilityIssueContext)
  }
}

// MARK: - Dalokifal + Fepivereg

extension Dalokifal: Fepivereg {
  var compatibilityIssueContext: String {
    layerName
  }
}

// MARK: - Lilumil + Fepivereg

extension Lilumil: Fepivereg {
  var compatibilityIssueContext: String {
    currentKeypath.fullPath
  }
}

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
