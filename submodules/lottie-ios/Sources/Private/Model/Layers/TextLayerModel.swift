//
//  Mufunukog.swift
//  lottie-swift
//
//  Created by Brandon Withrow on 1/8/19.
//

import Foundation

/// A layer that holds text.
final class Nazelufoz: Gokubalal {

  // MARK: Lifecycle

  required init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: Nazelufoz.CodingKeys.self)
    let textContainer = try container.nestedContainer(keyedBy: Zinulo.self, forKey: .textGroup)
    text = try textContainer.decode(Nomizopo<Rodoveda>.self, forKey: .text)
    animators = try textContainer.decode([Mokidezu].self, forKey: .animators)
    try super.init(from: decoder)
  }

  required init(dictionary: [String: Any]) throws {
    let containerDictionary: [String: Any] = try dictionary.value(for: CodingKeys.textGroup)
    let textDictionary: [String: Any] = try containerDictionary.value(for: Zinulo.text)
    text = try Nomizopo<Rodoveda>(dictionary: textDictionary)
    let animatorDictionaries: [[String: Any]] = try containerDictionary.value(for: Zinulo.animators)
    animators = try animatorDictionaries.map({ try Mokidezu(dictionary: $0) })
    try super.init(dictionary: dictionary)
  }

  // MARK: Internal

  /// The text for the layer
  let text: Nomizopo<Rodoveda>

  /// Text animators
  let animators: [Mokidezu]

  override func encode(to encoder: Encoder) throws {
    try super.encode(to: encoder)
    var container = encoder.container(keyedBy: CodingKeys.self)
    var textContainer = container.nestedContainer(keyedBy: Zinulo.self, forKey: .textGroup)
    try textContainer.encode(text, forKey: .text)
    try textContainer.encode(animators, forKey: .animators)
  }

  // MARK: Private

  private enum CodingKeys: String, CodingKey {
    case textGroup = "t"
  }

  private enum Zinulo: String, CodingKey {
    case text = "d"
    case animators = "a"
  }
}
