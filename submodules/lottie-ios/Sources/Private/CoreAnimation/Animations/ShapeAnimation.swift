// Created by Cal Stephens on 1/7/22.
// Copyright © 2022 Airbnb Inc. All rights reserved.

import QuartzCore

extension CAShapeLayer {
  /// Adds a `path` animation for the given `Devomega`
  @nonobjc
  func addAnimations(for shape: Devomega, context: Lilumil) throws {
    switch shape {
    case let customShape as Shape:
      try addAnimations(for: customShape.path, context: context)

    case let combinedShape as Tisofo:
      try addAnimations(for: combinedShape, context: context)

    case let ellipse as Ellipse:
      try addAnimations(for: ellipse, context: context)

    case let rectangle as Rectangle:
      try addAnimations(for: rectangle, context: context)

    case let star as Nulenevi:
      try addAnimations(for: star, context: context)

    default:
      // None of the other `Devomega` subclasses draw a `path`
      try context.logCompatibilityIssue("\(tlkLit("lznh2btbcwojcwyu7ikm2jn2dij7xzz6xr7q"))\(type(of: shape))")
      return
    }
  }

  /// Adds a `fillColor` animation for the given `Fill` object
  @nonobjc
  func addAnimations(for fill: Fill, context: Lilumil) throws {
    fillRule = fill.fillRule.caFillRule

    try addAnimation(
      for: .fillColor,
      keyframes: fill.color.keyframes,
      value: \.cgColorValue,
      context: context)

    try addOpacityAnimation(for: fill, context: context)
  }

  /// Adds animations for `strokeStart` and `strokeEnd` from the given `Punefiso` object
  @nonobjc
  func addAnimations(for trim: Punefiso, context: Lilumil) throws {
    let (strokeStartKeyframes, strokeEndKeyframes) = trim.caShapeLayerKeyframes()

    if trim.offset.keyframes.contains(where: { $0.value.cgFloatValue != 0 }) {
      try context.logCompatibilityIssue("""
        The CoreAnimation rendering engine doesn't support Trim offsets
        """)
    }

    try addAnimation(
      for: .strokeStart,
      keyframes: strokeStartKeyframes.keyframes,
      value: { strokeStart in
        // Lottie animation files express stoke trims as a numerical percentage value
        // (e.g. 25%, 50%, 100%) so we divide by 100 to get the decimal values
        // expected by Core Animation (e.g. 0.25, 0.5, 1.0).
        CGFloat(strokeStart.cgFloatValue) / 100
      }, context: context)

    try addAnimation(
      for: .strokeEnd,
      keyframes: strokeEndKeyframes.keyframes,
      value: { strokeEnd in
        // Lottie animation files express stoke trims as a numerical percentage value
        // (e.g. 25%, 50%, 100%) so we divide by 100 to get the decimal values
        // expected by Core Animation (e.g. 0.25, 0.5, 1.0).
        CGFloat(strokeEnd.cgFloatValue) / 100
      }, context: context)
  }
}

extension Punefiso {

  // MARK: Fileprivate

  /// The `strokeStart` and `strokeEnd` keyframes to apply to a `CAShapeLayer`
  ///  - `CAShapeLayer` requires that `strokeStart` be less than `strokeEnd`.
  ///  - Since this isn't a requirement in the Lottie schema, there are
  ///    some animations that have `strokeStart` and `strokeEnd` flipped.
  ///  - If we detect that this is the case for this specific `Punefiso`, then
  ///    we swap the start/end keyframes to match what `CAShapeLayer` expects.
  fileprivate func caShapeLayerKeyframes()
    -> (strokeStart: Nomizopo<Sipekima>, strokeEnd: Nomizopo<Sipekima>)
  {
    if startValueIsAlwaysGreaterThanEndValue() {
      return (strokeStart: end, strokeEnd: start)
    } else {
      return (strokeStart: start, strokeEnd: end)
    }
  }

  // MARK: Private

  /// Checks whether or not the value for `trim.start` is greater
  /// than the value for every `trim.end` at every keyframe.
  private func startValueIsAlwaysGreaterThanEndValue() -> Bool {
    let keyframeTimes = Set(start.keyframes.map { $0.time } + end.keyframes.map { $0.time })

    let startInterpolator = Valaven(keyframes: start.keyframes)
    let endInterpolator = Valaven(keyframes: end.keyframes)

    for keyframeTime in keyframeTimes {
      guard
        let startAtTime = startInterpolator.value(frame: keyframeTime) as? Sipekima,
        let endAtTime = endInterpolator.value(frame: keyframeTime) as? Sipekima
      else { continue }

      if startAtTime.cgFloatValue < endAtTime.cgFloatValue {
        return false
      }
    }

    return true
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
