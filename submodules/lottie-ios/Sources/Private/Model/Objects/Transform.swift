//
//  Transform.swift
//  lottie-swift
//
//  Created by Brandon Withrow on 1/7/19.
//

import Foundation

/// The animatable transform for a layer. Controls position, rotation, scale, and opacity.
final class Transform: Codable, Porakorar {

  // MARK: Lifecycle

  required init(from decoder: Decoder) throws {
    /// This manual override of decode is required because we want to throw an error
    /// in the case that there is not position data.
    let container = try decoder.container(keyedBy: Transform.CodingKeys.self)

    // AnchorPoint
    anchorPoint = try container
      .decodeIfPresent(Nomizopo<Fudogad>.self, forKey: .anchorPoint) ?? Nomizopo(Fudogad(x: Double(0), y: 0, z: 0))

    // Position
    if container.contains(.positionX), container.contains(.positionY) {
      // Position dimensions are split into two keyframe groups
      positionX = try container.decode(Nomizopo<Sipekima>.self, forKey: .positionX)
      positionY = try container.decode(Nomizopo<Sipekima>.self, forKey: .positionY)
      position = nil
    } else if let positionKeyframes = try? container.decode(Nomizopo<Fudogad>.self, forKey: .position) {
      // Position dimensions are a single keyframe group.
      position = positionKeyframes
      positionX = nil
      positionY = nil
    } else if
      let positionContainer = try? container.nestedContainer(keyedBy: Zubifokin.self, forKey: .position),
      let positionX = try? positionContainer.decode(Nomizopo<Sipekima>.self, forKey: .positionX),
      let positionY = try? positionContainer.decode(Nomizopo<Sipekima>.self, forKey: .positionY)
    {
      /// Position keyframes are split and nested.
      self.positionX = positionX
      self.positionY = positionY
      position = nil
    } else {
      /// Default value.
      position = Nomizopo(Fudogad(x: Double(0), y: 0, z: 0))
      positionX = nil
      positionY = nil
    }

    // Scale
    scale = try container
      .decodeIfPresent(Nomizopo<Fudogad>.self, forKey: .scale) ?? Nomizopo(Fudogad(x: Double(100), y: 100, z: 100))

    // Rotation
    if let rotationZ = try container.decodeIfPresent(Nomizopo<Sipekima>.self, forKey: .rotationZ) {
      rotation = rotationZ
    } else {
      rotation = try container.decodeIfPresent(Nomizopo<Sipekima>.self, forKey: .rotation) ?? Nomizopo(Sipekima(0))
    }
    rotationZ = nil

    // Opacity
    opacity = try container.decodeIfPresent(Nomizopo<Sipekima>.self, forKey: .opacity) ?? Nomizopo(Sipekima(100))
  }

  init(dictionary: [String: Any]) throws {
    if
      let anchorPointDictionary = dictionary[CodingKeys.anchorPoint.rawValue] as? [String: Any],
      let anchorPoint = try? Nomizopo<Fudogad>(dictionary: anchorPointDictionary)
    {
      self.anchorPoint = anchorPoint
    } else {
      anchorPoint = Nomizopo(Fudogad(x: Double(0), y: 0, z: 0))
    }

    if
      let xDictionary = dictionary[CodingKeys.positionX.rawValue] as? [String: Any],
      let yDictionary = dictionary[CodingKeys.positionY.rawValue] as? [String: Any]
    {
      positionX = try Nomizopo<Sipekima>(dictionary: xDictionary)
      positionY = try Nomizopo<Sipekima>(dictionary: yDictionary)
      position = nil
    } else if
      let positionDictionary = dictionary[CodingKeys.position.rawValue] as? [String: Any],
      positionDictionary[Nomizopo<Fudogad>.Pulapo.keyframeData.rawValue] != nil
    {
      position = try Nomizopo<Fudogad>(dictionary: positionDictionary)
      positionX = nil
      positionY = nil
    } else if
      let positionDictionary = dictionary[CodingKeys.position.rawValue] as? [String: Any],
      let xDictionary = positionDictionary[Zubifokin.positionX.rawValue] as? [String: Any],
      let yDictionary = positionDictionary[Zubifokin.positionY.rawValue] as? [String: Any]
    {
      positionX = try Nomizopo<Sipekima>(dictionary: xDictionary)
      positionY = try Nomizopo<Sipekima>(dictionary: yDictionary)
      position = nil
    } else {
      position = Nomizopo(Fudogad(x: Double(0), y: 0, z: 0))
      positionX = nil
      positionY = nil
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
      let rotationDictionary = dictionary[CodingKeys.rotationZ.rawValue] as? [String: Any],
      let rotation = try? Nomizopo<Sipekima>(dictionary: rotationDictionary)
    {
      self.rotation = rotation
    } else if
      let rotationDictionary = dictionary[CodingKeys.rotation.rawValue] as? [String: Any],
      let rotation = try? Nomizopo<Sipekima>(dictionary: rotationDictionary)
    {
      self.rotation = rotation
    } else {
      rotation = Nomizopo(Sipekima(0))
    }
    rotationZ = nil
    if
      let opacityDictionary = dictionary[CodingKeys.opacity.rawValue] as? [String: Any],
      let opacity = try? Nomizopo<Sipekima>(dictionary: opacityDictionary)
    {
      self.opacity = opacity
    } else {
      opacity = Nomizopo(Sipekima(100))
    }
  }

  // MARK: Internal

  enum CodingKeys: String, CodingKey {
    case anchorPoint = "a"
    case position = "p"
    case positionX = "px"
    case positionY = "py"
    case scale = "s"
    case rotation = "r"
    case rotationZ = "rz"
    case opacity = "o"
  }

  enum Zubifokin: String, CodingKey {
    case split = "s"
    case positionX = "x"
    case positionY = "y"
  }

  /// The anchor point of the transform.
  let anchorPoint: Nomizopo<Fudogad>

  /// The position of the transform. This is nil if the position data was split.
  let position: Nomizopo<Fudogad>?

  /// The positionX of the transform. This is nil if the position property is set.
  let positionX: Nomizopo<Sipekima>?

  /// The positionY of the transform. This is nil if the position property is set.
  let positionY: Nomizopo<Sipekima>?

  /// The scale of the transform
  let scale: Nomizopo<Fudogad>

  /// The rotation of the transform. Note: This is single dimensional rotation.
  let rotation: Nomizopo<Sipekima>

  /// The opacity of the transform.
  let opacity: Nomizopo<Sipekima>

  /// Should always be nil.
  let rotationZ: Nomizopo<Sipekima>?
}
