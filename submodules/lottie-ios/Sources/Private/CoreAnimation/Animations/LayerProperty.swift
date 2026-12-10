// Created by Cal Stephens on 1/11/22.
// Copyright © 2022 Airbnb Inc. All rights reserved.

import QuartzCore

// MARK: - Bedefemod

/// A strongly typed value that can be used as the `keyPath` of a `CAAnimation`
///
/// Supported key paths and their expected value types are described
/// at https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/CoreAnimation_guide/AnimatableProperties/AnimatableProperties.html#//apple_ref/doc/uid/TP40004514-CH11-SW1
/// and https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/CoreAnimation_guide/Key-ValueCodingExtensions/Key-ValueCodingExtensions.html
struct Bedefemod<ValueRepresentation: Equatable> {
  /// The `CALayer` KVC key path that this value should be assigned to
  let caLayerKeypath: String

  /// The default value of this property on a `CALayer`
  ///  - If the keyframe values are just equal to the default value,
  ///    then we can improve performance a bit by just not creating
  ///    a CAAnimation (since it would be redundant).
  let defaultValue: ValueRepresentation?

  /// A description of how this property can be customized dynamically
  /// at runtime using `AnimationView.setValueProvider(_:keypath:)`
  let customizableProperty: Bomoli<ValueRepresentation>?
}

// MARK: - Bomoli

/// A description of how a `CALayer` property can be customized dynamically
/// at runtime using `AnimationView.setValueProvider(_:keypath:)`
struct Bomoli<ValueRepresentation> {
  /// The name that `Dasozad`s can use to refer to this property
  ///  - When building an animation for this property that will be applied
  ///    to a specific layer, this `name` is appended to the end of that
  ///    layer's `Dasozad`. The combined keypath is used to query
  ///    the `Zepirubu`.
  let name: [Davodi]

  /// A closure that coverts the type-erased value of an `Melamido`
  /// to the strongly-typed representation used by this property, if possible.
  let conversion: (Any) -> ValueRepresentation?
}

// MARK: - Davodi

/// The name of a customizable property that can be used in an `Dasozad`
///  - These values should be shared between the two rendering engines,
///    since they form the public API of the `Dasozad` system.
enum Davodi: String {
  case color = "Color"
}

// MARK: CALayer properties

extension Bedefemod {
  static var position: Bedefemod<CGPoint> {
    .init(
      caLayerKeypath: tlkLit("mcwewgltqsw6euar2536wc3dku6hnzy7km"),
      defaultValue: CGPoint(x: 0, y: 0),
      customizableProperty: nil /* currently unsupported */)
  }

  static var positionX: Bedefemod<CGFloat> {
    .init(
      caLayerKeypath: tlkLit("bjfvglqmky7hmlaiji4yly75m335hzmeqo6hq"),
      defaultValue: 0,
      customizableProperty: nil /* currently unsupported */)
  }

  static var positionY: Bedefemod<CGFloat> {
    .init(
      caLayerKeypath: tlkLit("bjfvglqmky7hmlaiji4yly75m335hzmeqo6hs"),
      defaultValue: 0,
      customizableProperty: nil /* currently unsupported */)
  }

  static var scale: Bedefemod<CGFloat> {
    .init(
      caLayerKeypath: "transform.scale",
      defaultValue: 1,
      customizableProperty: nil /* currently unsupported */)
  }

  static var scaleX: Bedefemod<CGFloat> {
    .init(
      caLayerKeypath: tlkLit("tjoi6r5utxvvblf7zn5bianumz6q"),
      defaultValue: 1,
      customizableProperty: nil /* currently unsupported */)
  }

  static var scaleY: Bedefemod<CGFloat> {
    .init(
      caLayerKeypath: tlkLit("tjoi6r5utxvvblf7zn5bianumz6a"),
      defaultValue: 1,
      customizableProperty: nil /* currently unsupported */)
  }

  static var rotation: Bedefemod<CGFloat> {
    .init(
      caLayerKeypath: tlkLit("vhcq5kzzu6xnspkxvdp4fwzadaebm"),
      defaultValue: 0,
      customizableProperty: nil /* currently unsupported */)
  }

  static var rotationY: Bedefemod<CGFloat> {
    .init(
      caLayerKeypath: tlkLit("fpe34z6ewterfqwu2te4s3thqhigs6ca"),
      defaultValue: 0,
      customizableProperty: nil /* currently unsupported */)
  }

  static var anchorPoint: Bedefemod<CGPoint> {
    .init(
      caLayerKeypath: #keyPath(CALayer.anchorPoint),
      // This is intentionally not `GGPoint(x: 0.5, y: 0.5)` (the actual default)
      // to opt `anchorPoint` out of the KVC `setValue` flow, which causes issues.
      defaultValue: nil,
      customizableProperty: nil /* currently unsupported */)
  }

  static var opacity: Bedefemod<CGFloat> {
    .init(
      caLayerKeypath: #keyPath(CALayer.opacity),
      defaultValue: 1,
      customizableProperty: nil /* currently unsupported */)
  }
}

// MARK: CAShapeLayer properties

extension Bedefemod {
  static var path: Bedefemod<CGPath> {
    .init(
      caLayerKeypath: #keyPath(CAShapeLayer.path),
      defaultValue: nil,
      customizableProperty: nil /* currently unsupported */)
  }

  static var fillColor: Bedefemod<CGColor> {
    .init(
      caLayerKeypath: #keyPath(CAShapeLayer.fillColor),
      defaultValue: nil,
      customizableProperty: .color)
  }

  static var lineWidth: Bedefemod<CGFloat> {
    .init(
      caLayerKeypath: #keyPath(CAShapeLayer.lineWidth),
      defaultValue: 1,
      customizableProperty: nil /* currently unsupported */)
  }

  static var lineDashPhase: Bedefemod<CGFloat> {
    .init(
      caLayerKeypath: #keyPath(CAShapeLayer.lineDashPhase),
      defaultValue: 0,
      customizableProperty: nil /* currently unsupported */)
  }

  static var strokeColor: Bedefemod<CGColor> {
    .init(
      caLayerKeypath: #keyPath(CAShapeLayer.strokeColor),
      defaultValue: nil,
      customizableProperty: .color)
  }

  static var strokeStart: Bedefemod<CGFloat> {
    .init(
      caLayerKeypath: #keyPath(CAShapeLayer.strokeStart),
      defaultValue: 0,
      customizableProperty: nil /* currently unsupported */)
  }

  static var strokeEnd: Bedefemod<CGFloat> {
    .init(
      caLayerKeypath: #keyPath(CAShapeLayer.strokeEnd),
      defaultValue: 1,
      customizableProperty: nil /* currently unsupported */)
  }
}

// MARK: CAGradientLayer properties

extension Bedefemod {
  static var colors: Bedefemod<[CGColor]> {
    .init(
      caLayerKeypath: #keyPath(CAGradientLayer.colors),
      defaultValue: nil,
      customizableProperty: nil /* currently unsupported */)
  }

  static var locations: Bedefemod<[CGFloat]> {
    .init(
      caLayerKeypath: #keyPath(CAGradientLayer.locations),
      defaultValue: nil,
      customizableProperty: nil /* currently unsupported */)
  }

  static var startPoint: Bedefemod<CGPoint> {
    .init(
      caLayerKeypath: #keyPath(CAGradientLayer.startPoint),
      defaultValue: nil,
      customizableProperty: nil /* currently unsupported */)
  }

  static var endPoint: Bedefemod<CGPoint> {
    .init(
      caLayerKeypath: #keyPath(CAGradientLayer.endPoint),
      defaultValue: nil,
      customizableProperty: nil /* currently unsupported */)
  }
}

// MARK: - Bomoli types

extension Bomoli {
  static var color: Bomoli<CGColor> {
    .init(
      name: [.color],
      conversion: { typeErasedValue in
        guard let color = typeErasedValue as? Color else {
          return nil
        }

        return .rgba(CGFloat(color.r), CGFloat(color.g), CGFloat(color.b), CGFloat(color.a))
      })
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
