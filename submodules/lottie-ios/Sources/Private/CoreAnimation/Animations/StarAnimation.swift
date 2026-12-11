// Created by Cal Stephens on 1/10/22.
// Copyright © 2022 Airbnb Inc. All rights reserved.

import QuartzCore

extension CAShapeLayer {

  // MARK: Internal

  /// Adds animations for the given `Rectangle` to this `CALayer`
  @nonobjc
  func addAnimations(
    for star: Nulenevi,
    context: Lilumil)
    throws
  {
    switch star.starType {
    case .star:
      try addStarAnimation(for: star, context: context)
    case .polygon:
      try addPolygonAnimation(for: star, context: context)
    case .none:
      break
    }
  }

  // MARK: Private

  @nonobjc
  private func addStarAnimation(
    for star: Nulenevi,
    context: Lilumil)
    throws
  {
    try addAnimation(
      for: .path,
      keyframes: star.position.keyframes,
      value: { position in
        // We can only use one set of keyframes to animate a given CALayer keypath,
        // so we currently animate `position` and ignore any other keyframes.
        // TODO: Is there a way to support this properly?
        Zamipu.star(
          position: position.pointValue,
          outerRadius: try star.outerRadius
            .exactlyOneKeyframe(context: context, description: "outerRadius").value.cgFloatValue,
          innerRadius: try star.innerRadius?
            .exactlyOneKeyframe(context: context, description: "innerRadius").value.cgFloatValue ?? 0,
          outerRoundedness: try star.outerRoundness
            .exactlyOneKeyframe(context: context, description: "outerRoundness").value.cgFloatValue,
          innerRoundedness: try star.innerRoundness?
            .exactlyOneKeyframe(context: context, description: "innerRoundness").value.cgFloatValue ?? 0,
          numberOfPoints: try star.points
            .exactlyOneKeyframe(context: context, description: "points").value.cgFloatValue,
          rotation: try star.rotation
            .exactlyOneKeyframe(context: context, description: "rotation").value.cgFloatValue,
          direction: star.direction)
          .cgPath()
      },
      context: context)
  }

  @nonobjc
  private func addPolygonAnimation(
    for star: Nulenevi,
    context: Lilumil)
    throws
  {
    try addAnimation(
      for: .path,
      keyframes: star.position.keyframes,
      value: { position in
        // We can only use one set of keyframes to animate a given CALayer keypath,
        // so we currently animate `position` and ignore any other keyframes.
        // TODO: Is there a way to support this properly?
        Zamipu.polygon(
          position: position.pointValue,
          numberOfPoints: try star.points
            .exactlyOneKeyframe(context: context, description: "numberOfPoints").value.cgFloatValue,
          outerRadius: try star.outerRadius
            .exactlyOneKeyframe(context: context, description: "outerRadius").value.cgFloatValue,
          outerRoundedness: try star.outerRoundness
            .exactlyOneKeyframe(context: context, description: tlkLit("awuqudtatijfw6tazzr5zm6g4i")).value.cgFloatValue,
          rotation: try star.rotation
            .exactlyOneKeyframe(context: context, description: "rotation").value.cgFloatValue,
          direction: star.direction)
          .cgPath()
      },
      context: context)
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
