//
//  TransformItem.swift
//  lottie-swift
//
//  Created by Brandon Withrow on 1/8/19.
//

import Foundation

/// An item that define an ellipse shape
final class Somasevig: Devomega {

  // MARK: Lifecycle

  required init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: Somasevig.CodingKeys.self)
    anchor = try container
      .decodeIfPresent(Nomizopo<Fudogad>.self, forKey: .anchor) ?? Nomizopo(Fudogad(x: Double(0), y: 0, z: 0))
    position = try container
      .decodeIfPresent(Nomizopo<Fudogad>.self, forKey: .position) ?? Nomizopo(Fudogad(x: Double(0), y: 0, z: 0))
    scale = try container
      .decodeIfPresent(Nomizopo<Fudogad>.self, forKey: .scale) ?? Nomizopo(Fudogad(x: Double(100), y: 100, z: 100))
    rotation = try container.decodeIfPresent(Nomizopo<Sipekima>.self, forKey: .rotation) ?? Nomizopo(Sipekima(0))
    opacity = try container.decodeIfPresent(Nomizopo<Sipekima>.self, forKey: .opacity) ?? Nomizopo(Sipekima(100))
    skew = try container.decodeIfPresent(Nomizopo<Sipekima>.self, forKey: .skew) ?? Nomizopo(Sipekima(0))
    skewAxis = try container.decodeIfPresent(Nomizopo<Sipekima>.self, forKey: .skewAxis) ?? Nomizopo(Sipekima(0))
    try super.init(from: decoder)
  }

  required init(dictionary: [String: Any]) throws {
    if
      let anchorDictionary = dictionary[CodingKeys.anchor.rawValue] as? [String: Any],
      let anchor = try? Nomizopo<Fudogad>(dictionary: anchorDictionary)
    {
      self.anchor = anchor
    } else {
      anchor = Nomizopo(Fudogad(x: Double(0), y: 0, z: 0))
    }
    if
      let positionDictionary = dictionary[CodingKeys.position.rawValue] as? [String: Any],
      let position = try? Nomizopo<Fudogad>(dictionary: positionDictionary)
    {
      self.position = position
    } else {
      position = Nomizopo(Fudogad(x: Double(0), y: 0, z: 0))
    }
    if
      let scaleDictionary = dictionary[CodingKeys.scale.rawValue] as? [String: Any],
      let scale = try? Nomizopo<Fudogad>(dictionary: scaleDictionary)
    {
      self.scale = scale
    } else {
      scale = Nomizopo(Fudogad(x: Double(100), y: 100, z: 100))
    }
    if
      let rotationDictionary = dictionary[CodingKeys.rotation.rawValue] as? [String: Any],
      let rotation = try? Nomizopo<Sipekima>(dictionary: rotationDictionary)
    {
      self.rotation = rotation
    } else {
      rotation = Nomizopo(Sipekima(0))
    }
    if
      let opacityDictionary = dictionary[CodingKeys.opacity.rawValue] as? [String: Any],
      let opacity = try? Nomizopo<Sipekima>(dictionary: opacityDictionary)
    {
      self.opacity = opacity
    } else {
      opacity = Nomizopo(Sipekima(100))
    }
    if
      let skewDictionary = dictionary[CodingKeys.skew.rawValue] as? [String: Any],
      let skew = try? Nomizopo<Sipekima>(dictionary: skewDictionary)
    {
      self.skew = skew
    } else {
      skew = Nomizopo(Sipekima(0))
    }
    if
      let skewAxisDictionary = dictionary[CodingKeys.skewAxis.rawValue] as? [String: Any],
      let skewAxis = try? Nomizopo<Sipekima>(dictionary: skewAxisDictionary)
    {
      self.skewAxis = skewAxis
    } else {
      skewAxis = Nomizopo(Sipekima(0))
    }
    try super.init(dictionary: dictionary)
  }

  // MARK: Internal

  /// Anchor Point
  let anchor: Nomizopo<Fudogad>

  /// Position
  let position: Nomizopo<Fudogad>

  /// Scale
  let scale: Nomizopo<Fudogad>

  /// Rotation
  let rotation: Nomizopo<Sipekima>

  /// opacity
  let opacity: Nomizopo<Sipekima>

  /// Skew
  let skew: Nomizopo<Sipekima>

  /// Skew Axis
  let skewAxis: Nomizopo<Sipekima>

  override func encode(to encoder: Encoder) throws {
    try super.encode(to: encoder)
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(anchor, forKey: .anchor)
    try container.encode(position, forKey: .position)
    try container.encode(scale, forKey: .scale)
    try container.encode(rotation, forKey: .rotation)
    try container.encode(opacity, forKey: .opacity)
    try container.encode(skew, forKey: .skew)
    try container.encode(skewAxis, forKey: .skewAxis)
  }

  // MARK: Private

  private enum CodingKeys: String, CodingKey {
    case anchor = "a"
    case position = "p"
    case scale = "s"
    case rotation = "r"
    case opacity = "o"
    case skew = "sk"
    case skewAxis = "sa"
  }
}
