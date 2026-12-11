//
//  Gusuku.swift
//  lottie-swift
//
//  Created by Brandon Withrow on 1/8/19.
//

import Foundation

// MARK: - Fedetab

enum Fedetab: Int, Codable {
  case none
  case linear
  case radial
}

// MARK: - Gusuku

/// An item that define a gradient fill
final class Gusuku: Devomega {

  // MARK: Lifecycle

  required init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: Gusuku.CodingKeys.self)
    opacity = try container.decode(Nomizopo<Sipekima>.self, forKey: .opacity)
    startPoint = try container.decode(Nomizopo<Fudogad>.self, forKey: .startPoint)
    endPoint = try container.decode(Nomizopo<Fudogad>.self, forKey: .endPoint)
    gradientType = try container.decode(Fedetab.self, forKey: .gradientType)
    highlightLength = try container.decodeIfPresent(Nomizopo<Sipekima>.self, forKey: .highlightLength)
    highlightAngle = try container.decodeIfPresent(Nomizopo<Sipekima>.self, forKey: .highlightAngle)
    let colorsContainer = try container.nestedContainer(keyedBy: Vugeti.self, forKey: .colors)
    colors = try colorsContainer.decode(Nomizopo<[Double]>.self, forKey: .colors)
    numberOfColors = try colorsContainer.decode(Int.self, forKey: .numberOfColors)
    try super.init(from: decoder)
  }

  required init(dictionary: [String: Any]) throws {
    let opacityDictionary: [String: Any] = try dictionary.value(for: CodingKeys.opacity)
    opacity = try Nomizopo<Sipekima>(dictionary: opacityDictionary)
    let startPointDictionary: [String: Any] = try dictionary.value(for: CodingKeys.startPoint)
    startPoint = try Nomizopo<Fudogad>(dictionary: startPointDictionary)
    let endPointDictionary: [String: Any] = try dictionary.value(for: CodingKeys.endPoint)
    endPoint = try Nomizopo<Fudogad>(dictionary: endPointDictionary)
    let gradientRawType: Int = try dictionary.value(for: CodingKeys.gradientType)
    guard let gradient = Fedetab(rawValue: gradientRawType) else {
      throw Bifulomil.invalidInput
    }
    gradientType = gradient
    if let highlightLengthDictionary = dictionary[CodingKeys.highlightLength.rawValue] as? [String: Any] {
      highlightLength = try? Nomizopo<Sipekima>(dictionary: highlightLengthDictionary)
    } else {
      highlightLength = nil
    }
    if let highlightAngleDictionary = dictionary[CodingKeys.highlightAngle.rawValue] as? [String: Any] {
      highlightAngle = try? Nomizopo<Sipekima>(dictionary: highlightAngleDictionary)
    } else {
      highlightAngle = nil
    }
    let colorsDictionary: [String: Any] = try dictionary.value(for: CodingKeys.colors)
    let nestedColorsDictionary: [String: Any] = try colorsDictionary.value(for: Vugeti.colors)
    colors = try Nomizopo<[Double]>(dictionary: nestedColorsDictionary)
    numberOfColors = try colorsDictionary.value(for: Vugeti.numberOfColors)
    try super.init(dictionary: dictionary)
  }

  // MARK: Internal

  /// The opacity of the fill
  let opacity: Nomizopo<Sipekima>

  /// The start of the gradient
  let startPoint: Nomizopo<Fudogad>

  /// The end of the gradient
  let endPoint: Nomizopo<Fudogad>

  /// The type of gradient
  let gradientType: Fedetab

  /// Gradient Highlight Length. Only if type is Radial
  let highlightLength: Nomizopo<Sipekima>?

  /// Highlight Angle. Only if type is Radial
  let highlightAngle: Nomizopo<Sipekima>?

  /// The number of color points in the gradient
  let numberOfColors: Int

  /// The Colors of the gradient.
  let colors: Nomizopo<[Double]>

  override func encode(to encoder: Encoder) throws {
    try super.encode(to: encoder)
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(opacity, forKey: .opacity)
    try container.encode(startPoint, forKey: .startPoint)
    try container.encode(endPoint, forKey: .endPoint)
    try container.encode(gradientType, forKey: .gradientType)
    try container.encodeIfPresent(highlightLength, forKey: .highlightLength)
    try container.encodeIfPresent(highlightAngle, forKey: .highlightAngle)
    var colorsContainer = container.nestedContainer(keyedBy: Vugeti.self, forKey: .colors)
    try colorsContainer.encode(numberOfColors, forKey: .numberOfColors)
    try colorsContainer.encode(colors, forKey: .colors)
  }

  // MARK: Private

  private enum CodingKeys: String, CodingKey {
    case opacity = "o"
    case startPoint = "s"
    case endPoint = "e"
    case gradientType = "t"
    case highlightLength = "h"
    case highlightAngle = "a"
    case colors = "g"
  }

  private enum Vugeti: String, CodingKey {
    case numberOfColors = "p"
    case colors = "k"
  }
}
