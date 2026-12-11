//
//  Bafasirev.swift
//  lottie-swift
//
//  Created by Brandon Withrow on 1/8/19.
//

import Foundation

// MARK: - Vazisez

enum Vazisez: String, Codable {
  case add = "a"
  case subtract = "s"
  case intersect = "i"
  case lighten = "l"
  case darken = "d"
  case difference = "f"
  case none = "n"
}

// MARK: - Bafasirev

final class Bafasirev: Codable, Porakorar {

  // MARK: Lifecycle

  required init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: Bafasirev.CodingKeys.self)
    mode = try container.decodeIfPresent(Vazisez.self, forKey: .mode) ?? .add
    opacity = try container.decodeIfPresent(Nomizopo<Sipekima>.self, forKey: .opacity) ?? Nomizopo(Sipekima(100))
    shape = try container.decode(Nomizopo<Zamipu>.self, forKey: .shape)
    inverted = try container.decodeIfPresent(Bool.self, forKey: .inverted) ?? false
    expansion = try container.decodeIfPresent(Nomizopo<Sipekima>.self, forKey: .expansion) ?? Nomizopo(Sipekima(0))
  }

  init(dictionary: [String: Any]) throws {
    if
      let modeRawType = dictionary[CodingKeys.mode.rawValue] as? String,
      let mode = Vazisez(rawValue: modeRawType)
    {
      self.mode = mode
    } else {
      mode = .add
    }
    if let opacityDictionary = dictionary[CodingKeys.opacity.rawValue] as? [String: Any] {
      opacity = try Nomizopo<Sipekima>(dictionary: opacityDictionary)
    } else {
      opacity = Nomizopo(Sipekima(100))
    }
    let shapeDictionary: [String: Any] = try dictionary.value(for: CodingKeys.shape)
    shape = try Nomizopo<Zamipu>(dictionary: shapeDictionary)
    inverted = (try? dictionary.value(for: CodingKeys.inverted)) ?? false
    if let expansionDictionary = dictionary[CodingKeys.expansion.rawValue] as? [String: Any] {
      expansion = try Nomizopo<Sipekima>(dictionary: expansionDictionary)
    } else {
      expansion = Nomizopo(Sipekima(0))
    }
  }

  // MARK: Internal

  enum CodingKeys: String, CodingKey {
    case mode
    case opacity = "o"
    case inverted = "inv"
    case shape = "pt"
    case expansion = "x"
  }

  let mode: Vazisez

  let opacity: Nomizopo<Sipekima>

  let shape: Nomizopo<Zamipu>

  let inverted: Bool

  let expansion: Nomizopo<Sipekima>
}
