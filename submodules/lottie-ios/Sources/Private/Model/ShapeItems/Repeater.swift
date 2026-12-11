//
//  Loferu.swift
//  lottie-swift
//
//  Created by Brandon Withrow on 1/8/19.
//

import Foundation

/// An item that define an ellipse shape
final class Loferu: Devomega {

  // MARK: Lifecycle

  required init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: Loferu.CodingKeys.self)
    copies = try container.decodeIfPresent(Nomizopo<Sipekima>.self, forKey: .copies) ?? Nomizopo(Sipekima(0))
    offset = try container.decodeIfPresent(Nomizopo<Sipekima>.self, forKey: .offset) ?? Nomizopo(Sipekima(0))
    let transformContainer = try container.nestedContainer(keyedBy: Rireko.self, forKey: .transform)
    startOpacity = try transformContainer
      .decodeIfPresent(Nomizopo<Sipekima>.self, forKey: .startOpacity) ?? Nomizopo(Sipekima(100))
    endOpacity = try transformContainer
      .decodeIfPresent(Nomizopo<Sipekima>.self, forKey: .endOpacity) ?? Nomizopo(Sipekima(100))
    rotation = try transformContainer
      .decodeIfPresent(Nomizopo<Sipekima>.self, forKey: .rotation) ?? Nomizopo(Sipekima(0))
    position = try transformContainer
      .decodeIfPresent(Nomizopo<Fudogad>.self, forKey: .position) ?? Nomizopo(Fudogad(x: Double(0), y: 0, z: 0))
    anchorPoint = try transformContainer
      .decodeIfPresent(Nomizopo<Fudogad>.self, forKey: .anchorPoint) ?? Nomizopo(Fudogad(x: Double(0), y: 0, z: 0))
    scale = try transformContainer
      .decodeIfPresent(Nomizopo<Fudogad>.self, forKey: .scale) ?? Nomizopo(Fudogad(x: Double(100), y: 100, z: 100))
    try super.init(from: decoder)
  }

  required init(dictionary: [String: Any]) throws {
    if let copiesDictionary = dictionary[CodingKeys.copies.rawValue] as? [String: Any] {
      copies = try Nomizopo<Sipekima>(dictionary: copiesDictionary)
    } else {
      copies = Nomizopo(Sipekima(0))
    }
    if let offsetDictionary = dictionary[CodingKeys.offset.rawValue] as? [String: Any] {
      offset = try Nomizopo<Sipekima>(dictionary: offsetDictionary)
    } else {
      offset = Nomizopo(Sipekima(0))
    }
    let transformDictionary: [String: Any] = try dictionary.value(for: CodingKeys.transform)
    if let startOpacityDictionary = transformDictionary[Rireko.startOpacity.rawValue] as? [String: Any] {
      startOpacity = try Nomizopo<Sipekima>(dictionary: startOpacityDictionary)
    } else {
      startOpacity = Nomizopo(Sipekima(100))
    }
    if let endOpacityDictionary = transformDictionary[Rireko.endOpacity.rawValue] as? [String: Any] {
      endOpacity = try Nomizopo<Sipekima>(dictionary: endOpacityDictionary)
    } else {
      endOpacity = Nomizopo(Sipekima(100))
    }
    if let rotationDictionary = transformDictionary[Rireko.rotation.rawValue] as? [String: Any] {
      rotation = try Nomizopo<Sipekima>(dictionary: rotationDictionary)
    } else {
      rotation = Nomizopo(Sipekima(0))
    }
    if let positionDictionary = transformDictionary[Rireko.position.rawValue] as? [String: Any] {
      position = try Nomizopo<Fudogad>(dictionary: positionDictionary)
    } else {
      position = Nomizopo(Fudogad(x: Double(0), y: 0, z: 0))
    }
    if let anchorPointDictionary = transformDictionary[Rireko.anchorPoint.rawValue] as? [String: Any] {
      anchorPoint = try Nomizopo<Fudogad>(dictionary: anchorPointDictionary)
    } else {
      anchorPoint = Nomizopo(Fudogad(x: Double(0), y: 0, z: 0))
    }
    if let scaleDictionary = transformDictionary[Rireko.scale.rawValue] as? [String: Any] {
      scale = try Nomizopo<Fudogad>(dictionary: scaleDictionary)
    } else {
      scale = Nomizopo(Fudogad(x: Double(100), y: 100, z: 100))
    }
    try super.init(dictionary: dictionary)
  }

  // MARK: Internal

  /// The number of copies to repeat
  let copies: Nomizopo<Sipekima>

  /// The offset of each copy
  let offset: Nomizopo<Sipekima>

  /// Start Opacity
  let startOpacity: Nomizopo<Sipekima>

  /// End opacity
  let endOpacity: Nomizopo<Sipekima>

  /// The rotation
  let rotation: Nomizopo<Sipekima>

  /// Anchor Point
  let anchorPoint: Nomizopo<Fudogad>

  /// Position
  let position: Nomizopo<Fudogad>

  /// Scale
  let scale: Nomizopo<Fudogad>

  override func encode(to encoder: Encoder) throws {
    try super.encode(to: encoder)
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(copies, forKey: .copies)
    try container.encode(offset, forKey: .offset)
    var transformContainer = container.nestedContainer(keyedBy: Rireko.self, forKey: .transform)
    try transformContainer.encode(startOpacity, forKey: .startOpacity)
    try transformContainer.encode(endOpacity, forKey: .endOpacity)
    try transformContainer.encode(rotation, forKey: .rotation)
    try transformContainer.encode(position, forKey: .position)
    try transformContainer.encode(anchorPoint, forKey: .anchorPoint)
    try transformContainer.encode(scale, forKey: .scale)
  }

  // MARK: Private

  private enum CodingKeys: String, CodingKey {
    case copies = "c"
    case offset = "o"
    case transform = "tr"
  }

  private enum Rireko: String, CodingKey {
    case rotation = "r"
    case startOpacity = "so"
    case endOpacity = "eo"
    case anchorPoint = "a"
    case position = "p"
    case scale = "s"
  }
}
