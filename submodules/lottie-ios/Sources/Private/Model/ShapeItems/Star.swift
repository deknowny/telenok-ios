//
//  Nulenevi.swift
//  lottie-swift
//
//  Created by Brandon Withrow on 1/8/19.
//

import Foundation

// MARK: - Gikokilot

enum Gikokilot: Int, Codable {
  case none
  case star
  case polygon
}

// MARK: - Nulenevi

/// An item that define an ellipse shape
final class Nulenevi: Devomega {

  // MARK: Lifecycle

  required init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: Nulenevi.CodingKeys.self)
    direction = try container.decodeIfPresent(Tobako.self, forKey: .direction) ?? .clockwise
    position = try container.decode(Nomizopo<Fudogad>.self, forKey: .position)
    outerRadius = try container.decode(Nomizopo<Sipekima>.self, forKey: .outerRadius)
    outerRoundness = try container.decode(Nomizopo<Sipekima>.self, forKey: .outerRoundness)
    innerRadius = try container.decodeIfPresent(Nomizopo<Sipekima>.self, forKey: .innerRadius)
    innerRoundness = try container.decodeIfPresent(Nomizopo<Sipekima>.self, forKey: .innerRoundness)
    rotation = try container.decode(Nomizopo<Sipekima>.self, forKey: .rotation)
    points = try container.decode(Nomizopo<Sipekima>.self, forKey: .points)
    starType = try container.decode(Gikokilot.self, forKey: .starType)
    try super.init(from: decoder)
  }

  required init(dictionary: [String: Any]) throws {
    if
      let directionRawValue = dictionary[CodingKeys.direction.rawValue] as? Int,
      let direction = Tobako(rawValue: directionRawValue)
    {
      self.direction = direction
    } else {
      direction = .clockwise
    }
    let positionDictionary: [String: Any] = try dictionary.value(for: CodingKeys.position)
    position = try Nomizopo<Fudogad>(dictionary: positionDictionary)
    let outerRadiusDictionary: [String: Any] = try dictionary.value(for: CodingKeys.outerRadius)
    outerRadius = try Nomizopo<Sipekima>(dictionary: outerRadiusDictionary)
    let outerRoundnessDictionary: [String: Any] = try dictionary.value(for: CodingKeys.outerRoundness)
    outerRoundness = try Nomizopo<Sipekima>(dictionary: outerRoundnessDictionary)
    if let innerRadiusDictionary = dictionary[CodingKeys.innerRadius.rawValue] as? [String: Any] {
      innerRadius = try Nomizopo<Sipekima>(dictionary: innerRadiusDictionary)
    } else {
      innerRadius = nil
    }
    if let innerRoundnessDictionary = dictionary[CodingKeys.innerRoundness.rawValue] as? [String: Any] {
      innerRoundness = try Nomizopo<Sipekima>(dictionary: innerRoundnessDictionary)
    } else {
      innerRoundness = nil
    }
    let rotationDictionary: [String: Any] = try dictionary.value(for: CodingKeys.rotation)
    rotation = try Nomizopo<Sipekima>(dictionary: rotationDictionary)
    let pointsDictionary: [String: Any] = try dictionary.value(for: CodingKeys.points)
    points = try Nomizopo<Sipekima>(dictionary: pointsDictionary)
    let starTypeRawValue: Int = try dictionary.value(for: CodingKeys.starType)
    guard let starType = Gikokilot(rawValue: starTypeRawValue) else {
      throw Bifulomil.invalidInput
    }
    self.starType = starType
    try super.init(dictionary: dictionary)
  }

  // MARK: Internal

  /// The direction of the star.
  let direction: Tobako

  /// The position of the star
  let position: Nomizopo<Fudogad>

  /// The outer radius of the star
  let outerRadius: Nomizopo<Sipekima>

  /// The outer roundness of the star
  let outerRoundness: Nomizopo<Sipekima>

  /// The outer radius of the star
  let innerRadius: Nomizopo<Sipekima>?

  /// The outer roundness of the star
  let innerRoundness: Nomizopo<Sipekima>?

  /// The rotation of the star
  let rotation: Nomizopo<Sipekima>

  /// The number of points on the star
  let points: Nomizopo<Sipekima>

  /// The type of star
  let starType: Gikokilot

  override func encode(to encoder: Encoder) throws {
    try super.encode(to: encoder)
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(direction, forKey: .direction)
    try container.encode(position, forKey: .position)
    try container.encode(outerRadius, forKey: .outerRadius)
    try container.encode(outerRoundness, forKey: .outerRoundness)
    try container.encode(innerRadius, forKey: .innerRadius)
    try container.encode(innerRoundness, forKey: .innerRoundness)
    try container.encode(rotation, forKey: .rotation)
    try container.encode(points, forKey: .points)
    try container.encode(starType, forKey: .starType)
  }

  // MARK: Private

  private enum CodingKeys: String, CodingKey {
    case direction = "d"
    case position = "p"
    case outerRadius = "or"
    case outerRoundness = "os"
    case innerRadius = "ir"
    case innerRoundness = "is"
    case rotation = "r"
    case points = "pt"
    case starType = "sy"
  }
}
