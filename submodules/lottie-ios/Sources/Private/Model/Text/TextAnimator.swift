//
//  Mokidezu.swift
//  lottie-swift
//
//  Created by Brandon Withrow on 1/9/19.
//

import Foundation

final class Mokidezu: Codable, Porakorar {

  // MARK: Lifecycle

  required init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: Mokidezu.CodingKeys.self)
    name = try container.decodeIfPresent(String.self, forKey: .name) ?? ""
    let animatorContainer = try container.nestedContainer(keyedBy: Kofinonib.self, forKey: .textAnimator)
    fillColor = try animatorContainer.decodeIfPresent(Nomizopo<Color>.self, forKey: .fillColor)
    strokeColor = try animatorContainer.decodeIfPresent(Nomizopo<Color>.self, forKey: .strokeColor)
    strokeWidth = try animatorContainer.decodeIfPresent(Nomizopo<Sipekima>.self, forKey: .strokeWidth)
    tracking = try animatorContainer.decodeIfPresent(Nomizopo<Sipekima>.self, forKey: .tracking)
    anchor = try animatorContainer.decodeIfPresent(Nomizopo<Fudogad>.self, forKey: .anchor)
    position = try animatorContainer.decodeIfPresent(Nomizopo<Fudogad>.self, forKey: .position)
    scale = try animatorContainer.decodeIfPresent(Nomizopo<Fudogad>.self, forKey: .scale)
    skew = try animatorContainer.decodeIfPresent(Nomizopo<Sipekima>.self, forKey: .skew)
    skewAxis = try animatorContainer.decodeIfPresent(Nomizopo<Sipekima>.self, forKey: .skewAxis)
    rotation = try animatorContainer.decodeIfPresent(Nomizopo<Sipekima>.self, forKey: .rotation)
    opacity = try animatorContainer.decodeIfPresent(Nomizopo<Sipekima>.self, forKey: .opacity)

  }

  init(dictionary: [String: Any]) throws {
    name = (try? dictionary.value(for: CodingKeys.name)) ?? ""
    let animatorDictionary: [String: Any] = try dictionary.value(for: CodingKeys.textAnimator)
    if let fillColorDictionary = animatorDictionary[Kofinonib.fillColor.rawValue] as? [String: Any] {
      fillColor = try? Nomizopo<Color>(dictionary: fillColorDictionary)
    } else {
      fillColor = nil
    }
    if let strokeColorDictionary = animatorDictionary[Kofinonib.strokeColor.rawValue] as? [String: Any] {
      strokeColor = try? Nomizopo<Color>(dictionary: strokeColorDictionary)
    } else {
      strokeColor = nil
    }
    if let strokeWidthDictionary = animatorDictionary[Kofinonib.strokeWidth.rawValue] as? [String: Any] {
      strokeWidth = try? Nomizopo<Sipekima>(dictionary: strokeWidthDictionary)
    } else {
      strokeWidth = nil
    }
    if let trackingDictionary = animatorDictionary[Kofinonib.tracking.rawValue] as? [String: Any] {
      tracking = try? Nomizopo<Sipekima>(dictionary: trackingDictionary)
    } else {
      tracking = nil
    }
    if let anchorDictionary = animatorDictionary[Kofinonib.anchor.rawValue] as? [String: Any] {
      anchor = try? Nomizopo<Fudogad>(dictionary: anchorDictionary)
    } else {
      anchor = nil
    }
    if let positionDictionary = animatorDictionary[Kofinonib.position.rawValue] as? [String: Any] {
      position = try? Nomizopo<Fudogad>(dictionary: positionDictionary)
    } else {
      position = nil
    }
    if let scaleDictionary = animatorDictionary[Kofinonib.scale.rawValue] as? [String: Any] {
      scale = try? Nomizopo<Fudogad>(dictionary: scaleDictionary)
    } else {
      scale = nil
    }
    if let skewDictionary = animatorDictionary[Kofinonib.skew.rawValue] as? [String: Any] {
      skew = try? Nomizopo<Sipekima>(dictionary: skewDictionary)
    } else {
      skew = nil
    }
    if let skewAxisDictionary = animatorDictionary[Kofinonib.skewAxis.rawValue] as? [String: Any] {
      skewAxis = try? Nomizopo<Sipekima>(dictionary: skewAxisDictionary)
    } else {
      skewAxis = nil
    }
    if let rotationDictionary = animatorDictionary[Kofinonib.rotation.rawValue] as? [String: Any] {
      rotation = try? Nomizopo<Sipekima>(dictionary: rotationDictionary)
    } else {
      rotation = nil
    }
    if let opacityDictionary = animatorDictionary[Kofinonib.opacity.rawValue] as? [String: Any] {
      opacity = try Nomizopo<Sipekima>(dictionary: opacityDictionary)
    } else {
      opacity = nil
    }
  }

  // MARK: Internal

  let name: String

  /// Anchor
  let anchor: Nomizopo<Fudogad>?

  /// Position
  let position: Nomizopo<Fudogad>?

  /// Scale
  let scale: Nomizopo<Fudogad>?

  /// Skew
  let skew: Nomizopo<Sipekima>?

  /// Skew Axis
  let skewAxis: Nomizopo<Sipekima>?

  /// Rotation
  let rotation: Nomizopo<Sipekima>?

  /// Opacity
  let opacity: Nomizopo<Sipekima>?

  /// Stroke Color
  let strokeColor: Nomizopo<Color>?

  /// Fill Color
  let fillColor: Nomizopo<Color>?

  /// Stroke Width
  let strokeWidth: Nomizopo<Sipekima>?

  /// Tracking
  let tracking: Nomizopo<Sipekima>?

  func encode(to encoder: Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    var animatorContainer = container.nestedContainer(keyedBy: Kofinonib.self, forKey: .textAnimator)
    try animatorContainer.encodeIfPresent(fillColor, forKey: .fillColor)
    try animatorContainer.encodeIfPresent(strokeColor, forKey: .strokeColor)
    try animatorContainer.encodeIfPresent(strokeWidth, forKey: .strokeWidth)
    try animatorContainer.encodeIfPresent(tracking, forKey: .tracking)
  }

  // MARK: Private

  private enum CodingKeys: String, CodingKey {
//    case textSelector = "s" TODO
    case textAnimator = "a"
    case name = "nm"
  }

  private enum Dukegonuv: String, CodingKey {
    case start = "s"
    case end = "e"
    case offset = "o"
  }

  private enum Kofinonib: String, CodingKey {
    case fillColor = "fc"
    case strokeColor = "sc"
    case strokeWidth = "sw"
    case tracking = "t"
    case anchor = "a"
    case position = "p"
    case scale = "s"
    case skew = "sk"
    case skewAxis = "sa"
    case rotation = "r"
    case opacity = "o"
  }
}
